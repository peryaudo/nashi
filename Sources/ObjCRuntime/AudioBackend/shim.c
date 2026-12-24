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

void nashi_audio_clip_free(NashiAudioClip *clip) {
    ma_free(clip->samples, NULL);
    *clip = (NashiAudioClip){0};
}

static float held(float value, float low, float high) {
    if (isnan(value)) return 0;
    return value < low ? low : value > high ? high : value;
}

int nashi_audio_mix(NashiAudioVoice *voice, float *out, uint64_t frames, uint32_t rate) {
    const NashiAudioClip *clip = &voice->clip;
    if (clip->frames == 0 || clip->channels < 1 || clip->channels > 2 || rate == 0) return 0;
    double step = (double)clip->sample_rate / rate;
    float pan = held(voice->pan, -1, 1);
    float left = pan > 0 ? 1 - pan : 1, right = pan < 0 ? 1 + pan : 1;
    for (uint64_t i = 0; i < frames; i++) {
        if (voice->delay > 0) {
            voice->delay -= 1.0 / rate;
            continue;
        }
        while (voice->position >= clip->frames) {
            if (voice->passes_left == 0) return 0;
            if (voice->passes_left > 0) voice->passes_left--;
            voice->position -= clip->frames;
        }
        if (voice->fade > 0) {
            double part = 1.0 / rate / voice->fade;
            voice->volume += (voice->target_volume - voice->volume) * (float)(part < 1 ? part : 1);
            voice->fade -= 1.0 / rate;
        } else {
            voice->volume = voice->target_volume;
        }
        float volume = held(voice->volume, 0, 1);
        uint64_t at = (uint64_t)voice->position;
        uint64_t next = at + 1 < clip->frames ? at + 1 : voice->passes_left != 0 ? 0 : at;
        float between = (float)(voice->position - at);
        for (uint32_t side = 0; side < 2; side++) {
            uint32_t channel = clip->channels == 2 ? side : 0;
            float a = clip->samples[at * clip->channels + channel];
            float b = clip->samples[next * clip->channels + channel];
            out[2 * i + side] += (a + (b - a) * between) * volume * (side == 0 ? left : right);
        }
        voice->position += step;
    }
    return voice->position < clip->frames || voice->passes_left != 0;
}

typedef struct Playing {
    uint64_t key;
    NashiAudioVoice voice;
    struct Playing *next;
} Playing;

static pthread_mutex_t output_lock = PTHREAD_MUTEX_INITIALIZER;
static Playing *playing;
static ma_context output_context;
static ma_device output_device;
static int output_opened;

static void output_data(ma_device *device, void *out, const void *in, ma_uint32 frames) {
    (void)in;
    pthread_mutex_lock(&output_lock);
    for (Playing **link = &playing; *link;) {
        Playing *one = *link;
        if (nashi_audio_mix(&one->voice, out, frames, device->sampleRate)) {
            link = &one->next;
        } else {
            *link = one->next;
            free(one);
        }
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

void nashi_audio_output_set(uint64_t key, const NashiAudioVoice *voice) {
    pthread_mutex_lock(&output_lock);
    Playing **link = &playing;
    while (*link && (*link)->key != key) link = &(*link)->next;
    Playing *one = *link;
    if (voice == NULL) {
        if (one) {
            *link = one->next;
            free(one);
        }
    } else {
        if (one == NULL) {
            one = calloc(1, sizeof *one);
            if (one == NULL) abort();
            one->key = key;
            *link = one;
        }
        one->voice = *voice;
    }
    pthread_mutex_unlock(&output_lock);
}

int nashi_audio_output_is_playing(uint64_t key) {
    pthread_mutex_lock(&output_lock);
    Playing *one = playing;
    while (one && one->key != key) one = one->next;
    int found = one != NULL;
    pthread_mutex_unlock(&output_lock);
    return found;
}
