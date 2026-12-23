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
