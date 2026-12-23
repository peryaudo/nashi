// SPDX-License-Identifier: Apache-2.0
// Nashi's C interface to the vendored miniaudio, for AVFAudio (ADR-0313).
#pragma once
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Decoded audio: `frames` frames of `channels` interleaved float samples each.
typedef struct {
    float *samples;
    uint64_t frames;
    uint32_t channels;
    uint32_t sample_rate;
} NashiAudioClip;

// Decodes a whole file held in memory at its own channel count and sample rate. Returns 0 and
// fills `clip`, which nashi_audio_clip_free releases; otherwise returns miniaudio's result
// code, which is negative, and leaves `clip` empty. No sound device is opened.
__attribute__((visibility("default"))) int nashi_audio_decode(const void *bytes, size_t count, NashiAudioClip *clip);

__attribute__((visibility("default"))) void nashi_audio_clip_free(NashiAudioClip *clip);

#ifdef __cplusplus
}
#endif
