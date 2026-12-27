// SPDX-License-Identifier: Apache-2.0
// The one translation unit that holds miniaudio's implementation. A device is opened only by
// the ALSA, PulseAudio and null backends, which load their libraries when asked for.
#define MA_ENABLE_ONLY_SPECIFIC_BACKENDS
#define MA_ENABLE_ALSA
#define MA_ENABLE_PULSEAUDIO
#define MA_ENABLE_NULL
#define MA_NO_ENCODING
#define MINIAUDIO_IMPLEMENTATION
#include <miniaudio.h>

#include "../../../ThirdParty/sonic/sonic.c"

#include <limits.h>
#include <math.h>
#include <pthread.h>
#include <stdlib.h>

#include "shim.h"

int nashi_audio_decode(const void *bytes, size_t count, NashiAudioClip *clip) {
    *clip = (NashiAudioClip){0};
    ma_decoder_config config = ma_decoder_config_init(ma_format_f32, 0, 0);
    ma_uint64 frames = 0;
    void *samples = NULL;
    ma_result result = ma_decode_memory(bytes, count, &config, &frames, &samples);
    if (result != MA_SUCCESS) return result;
    *clip = (NashiAudioClip){samples, frames, config.channels, config.sampleRate};
    return 0;
}

#ifndef NASHI_HAVE_AAC
int nashi_audio_has_aac(void) {
    return 0;
}
#endif

void nashi_audio_clip_free(NashiAudioClip *clip) {
    ma_free(clip->samples, NULL);
    *clip = (NashiAudioClip){0};
}

static float held(float value, float low, float high) {
    if (isnan(value)) return 0;
    return value < low ? low : value > high ? high : value;
}

int nashi_audio_stretch(const NashiAudioClip *clip, double speed, NashiAudioClip *stretched) {
    *stretched = (NashiAudioClip){0};
    if (!(speed >= SONIC_MIN_SPEED && speed <= SONIC_MAX_SPEED) || clip->frames > INT_MAX / 32 ||
        clip->sample_rate < SONIC_MIN_SAMPLE_RATE || clip->sample_rate > SONIC_MAX_SAMPLE_RATE) return -1;
    sonicStream stream = sonicCreateStream((int)clip->sample_rate, (int)clip->channels);
    if (stream == NULL) return -1;
    sonicSetSpeed(stream, (float)speed);
    int result = -1;
    if (sonicWriteFloatToStream(stream, clip->samples, (int)clip->frames) && sonicFlushStream(stream)) {
        int frames = sonicSamplesAvailable(stream);
        float *samples = frames > 0 ? ma_malloc((size_t)frames * clip->channels * sizeof *samples, NULL) : NULL;
        if (samples != NULL) {
            frames = sonicReadFloatFromStream(stream, samples, frames);
            *stretched = (NashiAudioClip){samples, (uint64_t)frames, clip->channels, clip->sample_rate};
            result = 0;
        }
    }
    sonicDestroyStream(stream);
    return result;
}

static int stretches(double speed) {
    return speed != 0 && speed != 1;
}

static int has_more(const NashiAudioVoice *voice) {
    return voice->position < voice->clip.frames || voice->last_pass < 0 || voice->pass < voice->last_pass;
}

int nashi_audio_mix(NashiAudioVoice *voice, float *out, uint64_t frames, uint32_t rate) {
    const NashiAudioClip *clip = &voice->clip;
    if (clip->frames == 0 || clip->channels < 1 || clip->channels > 2 || rate == 0) return 0;
    const NashiAudioClip *source = stretches(voice->speed) ? &voice->stretched : clip;
    if (source->frames == 0) return 0;
    double step = voice->speed * clip->sample_rate / rate;
    double scale = stretches(voice->speed) ? 1 / voice->speed : 1;
    float pan = held(voice->pan, -1, 1);
    float left = pan > 0 ? 1 - pan : 1, right = pan < 0 ? 1 + pan : 1;
    for (uint64_t i = 0; i < frames; i++) {
        if (voice->delay > 0) {
            voice->delay -= 1.0 / rate;
            continue;
        }
        while (voice->position >= clip->frames) {
            if (voice->last_pass >= 0 && voice->pass >= voice->last_pass) return 0;
            voice->pass++;
            voice->position -= clip->frames;
        }
        if (voice->fade > 0) {
            double part = 1.0 / rate / voice->fade;
            voice->volume += (voice->target_volume - voice->volume) * (float)(part < 1 ? part : 1);
            voice->fade -= 1.0 / rate;
        } else {
            voice->volume = voice->target_volume;
        }
        if (voice->speed == 0) continue;
        float volume = held(voice->volume, 0, 1);
        double read = voice->position * scale;
        if (read > source->frames - 1) read = source->frames - 1;
        uint64_t at = (uint64_t)read;
        int goes_on = voice->last_pass < 0 || voice->pass < voice->last_pass;
        uint64_t next = at + 1 < source->frames ? at + 1 : goes_on ? 0 : at;
        float between = (float)(read - at);
        for (uint32_t side = 0; side < 2; side++) {
            uint32_t channel = source->channels == 2 ? side : 0;
            float a = source->samples[at * source->channels + channel];
            float b = source->samples[next * source->channels + channel];
            out[2 * i + side] += (a + (b - a) * between) * volume * (side == 0 ? left : right);
        }
        voice->position += step;
    }
    return has_more(voice);
}

typedef struct Playing {
    uint64_t key;
    NashiAudioVoice voice;
    double stretched_speed; // the speed `voice.stretched` was made for; 0 without one
    struct Playing *next;
} Playing;

static pthread_mutex_t output_lock = PTHREAD_MUTEX_INITIALIZER;
static Playing *playing;
static ma_context output_context;
static ma_device output_device;
static int output_opened;

// An ended voice stays, silent, until it is taken off: the callback frees nothing, and a later
// pass added to it is still heard from where it is.
static void output_data(ma_device *device, void *out, const void *in, ma_uint32 frames) {
    (void)in;
    pthread_mutex_lock(&output_lock);
    for (Playing *one = playing; one; one = one->next) {
        nashi_audio_mix(&one->voice, out, frames, device->sampleRate);
    }
    pthread_mutex_unlock(&output_lock);
}

int nashi_audio_output_open(int silent) {
    if (output_opened) return 0;
    // The silent backend is used only when asked for, never in place of a device that is missing.
    ma_backend devices[] = {ma_backend_pulseaudio, ma_backend_alsa}, none[] = {ma_backend_null};
    ma_result result = ma_context_init(silent ? none : devices, silent ? 1 : 2, NULL, &output_context);
    if (result != MA_SUCCESS) return result;
    ma_device_config config = ma_device_config_init(ma_device_type_playback);
    config.playback.format = ma_format_f32;
    config.playback.channels = 2;
    config.dataCallback = output_data;
    result = ma_device_init(&output_context, &config, &output_device);
    if (result == MA_SUCCESS) {
        result = ma_device_start(&output_device);
        if (result != MA_SUCCESS) ma_device_uninit(&output_device);
    }
    if (result != MA_SUCCESS) {
        ma_context_uninit(&output_context);
        return result;
    }
    output_opened = 1;
    return 0;
}

// The link that holds the voice named `key`, or the end of the list. Called with the lock held.
static Playing **output_find(uint64_t key) {
    Playing **link = &playing;
    while (*link && (*link)->key != key) link = &(*link)->next;
    return link;
}

int nashi_audio_output_set(uint64_t key, const NashiAudioVoice *voice) {
    // Callers of one key take turns, so what is read here still holds when the lock is taken again;
    // the stretching is done without the lock, which the device's thread waits for.
    pthread_mutex_lock(&output_lock);
    Playing *one = *output_find(key);
    double made = one ? one->stretched_speed : 0;
    pthread_mutex_unlock(&output_lock);
    NashiAudioClip stretched = {0}, unused = {0};
    if (voice && stretches(voice->speed) && voice->speed != made &&
        nashi_audio_stretch(&voice->clip, voice->speed, &stretched) != 0) return -1;
    pthread_mutex_lock(&output_lock);
    Playing **link = output_find(key);
    one = *link;
    if (voice == NULL) {
        if (one) {
            *link = one->next;
            unused = one->voice.stretched;
            free(one);
        }
    } else {
        if (one == NULL) {
            one = calloc(1, sizeof *one);
            if (one == NULL) abort();
            one->key = key;
            one->voice.start = voice->start + 1;
            *link = one;
        }
        NashiAudioVoice next = *voice;
        if (one->voice.start == voice->start) {
            next.position = one->voice.position;
            next.delay = one->voice.delay;
            next.pass = one->voice.pass;
        }
        if (stretched.samples) {
            unused = one->voice.stretched;
            one->stretched_speed = voice->speed;
        } else {
            stretched = one->voice.stretched;
        }
        next.stretched = stretched;
        one->voice = next;
    }
    pthread_mutex_unlock(&output_lock);
    nashi_audio_clip_free(&unused);
    return 0;
}

int nashi_audio_output_is_playing(uint64_t key) {
    pthread_mutex_lock(&output_lock);
    Playing *one = *output_find(key);
    int found = one != NULL && has_more(&one->voice);
    pthread_mutex_unlock(&output_lock);
    return found;
}
