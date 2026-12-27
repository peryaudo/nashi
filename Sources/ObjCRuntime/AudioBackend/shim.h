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

// Whether the optional shared libraries are present and report an accepted license.
__attribute__((visibility("default"))) int nashi_audio_has_aac(void);

__attribute__((visibility("default"))) void nashi_audio_clip_free(NashiAudioClip *clip);

// `clip` at `speed` times its pace with its pitch kept, by the vendored libsonic. Returns 0 and
// fills `stretched`, which nashi_audio_clip_free releases; -1 for a speed outside 0.05...20, a
// sample rate outside 1000...500000 Hz or too little memory, leaving `stretched` empty.
__attribute__((visibility("default"))) int nashi_audio_stretch(const NashiAudioClip *clip, double speed, NashiAudioClip *stretched);

// One sound being heard: a clip of one or two channels and how it is played.
typedef struct {
    NashiAudioClip clip;      // the samples stay the caller's
    NashiAudioClip stretched; // the clip at `speed`, read in its place when `speed` is neither 0 nor 1
    double speed;             // clip time per device time; 0 holds the sound where it is
    double position;          // the next frame of `clip`, fractional between frames
    double delay;             // seconds of silence before it starts
    uint64_t start;           // the caller's count of the places it has started from
    int64_t pass;             // the pass being heard, from 0
    int64_t last_pass;        // the pass after which it ends; negative without end
    float volume;             // the volume now
    float target_volume;      // the volume after `fade` seconds
    double fade;
    float pan;                // -1 left, 0 both, 1 right
} NashiAudioVoice;

// Adds `frames` stereo frames of `voice` at `rate` frames a second to `out` (interleaved) and
// moves the voice on. Volume and pan are held to their ranges; a NaN volume is silence and a NaN
// pan the center. Returns 1 while the voice has more to play, 0 when it has ended.
__attribute__((visibility("default"))) int nashi_audio_mix(NashiAudioVoice *voice, float *out, uint64_t frames, uint32_t rate);

// Opens the sound device once for the process: PulseAudio or ALSA, or the silent backend if
// `silent` is not 0. Returns 0, or miniaudio's negative result.
__attribute__((visibility("default"))) int nashi_audio_output_open(int silent);

// Puts the voice named `key` on the device, or takes it off if `voice` is NULL. A voice already
// there with the same `start` keeps the position, delay and pass the device has reached and takes
// everything else; any other replaces it. `stretched` is made here and the caller's is not read.
// The samples of `clip` must live until the voice has been taken off. Returns 0, or -1 if
// nashi_audio_stretch failed, which leaves the device as it was.
__attribute__((visibility("default"))) int nashi_audio_output_set(uint64_t key, const NashiAudioVoice *voice);

// 1 while the voice named `key` is on the device and has not ended.
__attribute__((visibility("default"))) int nashi_audio_output_is_playing(uint64_t key);

#ifdef __cplusplus
}
#endif
