<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioPlayer: known gaps

- Formats other than MP3 and WAV (AAC among them) are not decoded and trap by name (ADR-0313 (3)).
- `channelAssignments` is not declared until AVFAudio/AVAudioSession declares `AVAudioSessionChannelDescription`.
  The public probe `channel_assignments_fresh` fails to compile until then.
- `currentDevice` (macOS) and `intendedSpatialExperience` (visionOS) are not declared.
- Of `AVAudioFormat` only `sampleRate`, `channelCount`, `commonFormat`, `isInterleaved`, `isStandard`, `settings` and
  the coding members are declared: no public initializer, `channelLayout`, `streamDescription`, `formatDescription`,
  `magicCookie` or `isEqual(_:)` of its own.
- `AVFileType`, the usual source of a file type hint, belongs to AVFoundation and is not declared; a hint is passed
  as its UTI string.
- The audio setting keys for encoders, sample rate conversion, bit rates and channel layouts are not declared.
- The error domain and codes of a failed creation have no documentation page; they are specified from oracle
  records alone.
- Interruption callbacks are deprecated and never come: a run has no interruption source.
- On a sound device (`--audio device`) a rate other than 1 and more than two channels trap: no pitch-keeping time
  stretch is chosen. The device path is tested on miniaudio's silent backend only; nothing checks what is heard.
- A decoding error during playback cannot happen, since the whole file is decoded at creation:
  `audioPlayerDecodeErrorDidOccur` is never called.
