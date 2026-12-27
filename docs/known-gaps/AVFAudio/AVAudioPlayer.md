<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioPlayer: known gaps

- Formats other than MP3 and WAV trap by name (ADR-0313 (3)). The optional LGPL FFmpeg libraries are
  available to the audio backend when installed (ADR-0406). AAC playback is tracked by
  `AVFAudio/AACDecoding` in BACKLOG.md.
- The public probe `channel_assignments_fresh` fails to compile because `AVAudioPlayer.channelAssignments`
  is undeclared. `AVAudioSessionChannelDescription`, its element type, is now declared by AVAudioSession.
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
- On a sound device (`--audio device`) more than two channels trap, and so does a rate above 20 or between 0 and
  0.05, or a changed rate of samples outside 1000...500000 Hz. A change of rate makes the whole sound anew on the
  caller's thread, which a long file feels. The device path is tested against ALSA's file and null devices only;
  nobody has listened to it.
- A decoding error during playback cannot happen, since the whole file is decoded at creation:
  `audioPlayerDecodeErrorDidOccur` is never called.
- Review finding open, not verified against the oracle: `Sources/AVFAudio/AVAudioPlayer.swift`:103: When `audioPlayerDidFinishPlaying(_:successfully:)` is delivered while the main run loop is in the tracking mode (during a scroll or touch) is not verified.
- Review finding open, not verified against the oracle: `Sources/AVFAudio/AVAudioPlayer.swift`:57: Whether a subclass of `AVAudioPlayer` can call `super.init(contentsOf:)`, `super.init(contentsOf:fileTypeHint:)`, `super.init(data:)` and `super.init(data:fileTypeHint:)` from its own initializer is not verified.
- Open, not verified against the oracle: the meter's windows and decay. `averagePower(forChannel:)` takes the last
  0.2 s and `peakPower(forChannel:)` the last second, windows of Nashi's own; timed reads did not agree across oracle
  runs. A golden bounds them only 60 ms and 360 ms after one step down (`meter_sine_playing`), so a reading at another
  time after a change of level, or after a loop restart, may differ from iOS.
