<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioPlayer

`AVAudioPlayer` with `AVAudioPlayerDelegate`, for MP3 and WAV (PROMPT.md §8; ADR-0313 (1), (3)). No golden exists yet:
behavior not under "Documented behavior" is unknown.

## Sources

Read 2026-12-23, one page at a time, as JSON under `https://developer.apple.com/tutorials/data/documentation/...`.
`A` stands for `https://developer.apple.com/documentation/avfaudio`, `P` for `A/avaudioplayer`, `Q` for
`A/avaudioplayerdelegate`, `F` for `A/avaudioformat`. The pages of `P`, `Q` and `F`, and of every member named below,
were read; each `api-docs/AVFAudio.json` entry carries its `url` (the case and `init(rawValue:)` pages of
`A/avaudiocommonformat` were not opened). Also read: `A/audio-settings`, the seven `A/avformatidkey`-style key
pages, `A/avaudiocommonformat`, `A/avaudiochannelcount`, and
`https://developer.apple.com/documentation/avfoundation/avfiletype` with its `mp3` and `wav` pages.

## Scope

Transcribed whole: `AVAudioPlayer` (except `currentDevice`, macOS only, and `intendedSpatialExperience`, visionOS
only), `AVAudioPlayerDelegate`, `AVAudioCommonFormat`, `AVAudioChannelCount`. `AVAudioFormat` has only what a
player's `format` is read with (`membersTranscribed` false). Of the audio setting keys, the seven that describe
decoded audio are listed.

`channelAssignments` is listed and **not declared**: its element type `AVAudioSessionChannelDescription` belongs to
the area AVFAudio/AVAudioSession, which declares it. It is declared once that area is on `main`; a second
declaration of the class would not compile.

## Documented behavior

- D1. A player is made from a local file URL or from audio data in memory, each with or without a file type hint (a
  UTI string; `public.mp3`, `com.microsoft.waveform-audio`). Creation throws on failure. The hint helps when the type
  cannot be told from the content or the data is damaged (`P/init(contentsof:filetypehint:)`, the AVFileType pages).
- D2. `prepareToPlay()` preloads and acquires the hardware, activates the audio session, and answers whether it
  succeeded. `stop()` and reaching the end undo it (`P/preparetoplay()`).
- D3. `play()` starts asynchronously, prepares if needed, answers whether playback started (`P/play()`).
- D4. `play(atTime:)` starts at a time of the output device's clock that is later than `deviceCurrentTime`; it too
  prepares if needed (`P/play(attime:)`).
- D5. `pause()` keeps the resources and leaves playback ready to resume where it stopped (`P/pause()`).
- D6. `stop()` releases what preparing acquired and does not set `currentTime` to 0 (`P/stop()`).
- D7. `volume` goes from 0.0 (silent) to 1.0 (full) (`P/volume`). `setVolume(_:fadeDuration:)` moves to a volume over
  a duration in seconds (`P/setvolume(_:fadeduration:)`).
- D8. `pan`: -1.0 full left, 0.0 center, 1.0 full right (`P/pan`).
- D9. `rate` defaults to 1.0, supports 0.5 to 2.0, does not change pitch, and needs `enableRate` true, which is set
  after creation and before `prepareToPlay()` (`P/rate`, `P/enablerate`).
- D10. `numberOfLoops` defaults to 0 (played once); n > 0 plays n + 1 times; negative loops until `stop()`
  (`P/numberofloops`).
- D11. `currentTime` is the offset in seconds from the start: the position while playing, else where `play()` starts.
  Setting it seeks (`P/currenttime`).
- D12. `deviceCurrentTime` increases while any connected player plays or is paused, and is 0.0 again when none does
  (`P/devicecurrenttime`).
- D13. `url` is nil for a player made from data; `data` is nil for one made from a URL (`P/url`, `P/data`).
- D14. `channelAssignments` is nil by default; a non-nil value has `numberOfChannels` entries (`P/channelassignments`).
- D15. Metering is off by default. `updateMeters()` refreshes the values; `averagePower(forChannel:)` and
  `peakPower(forChannel:)` answer dBFS from -160 to 0 for a zero-based channel (`P/ismeteringenabled`,
  `P/averagepower(forchannel:)`, `P/peakpower(forchannel:)`).
- D16. The delegate is weak. The protocol is `@MainActor` and every method optional. `audioPlayerDidFinishPlaying`
  reports the end of playback with a success flag, and is not called for an interruption;
  `audioPlayerDecodeErrorDidOccur` reports a decoding error during playback. The four interruption methods are
  deprecated (`Q` and its member pages).
- D17. `AVAudioFormat` is immutable; `isStandard` concerns deinterleaved native-endian float (the page's abstract),
  and its discussion names float32; `isInterleaved` is only meaningful for PCM; `settings` is nil for formats it
  cannot express (`F/isstandard`, `F/isinterleaved`, `F/settings`). The declared type of `settings` is not optional.

## Compiler observations

Oracle run of 2026-12-23 (iOS 26.2 simulator SDK, build errors of the compile probes):

- C1. `AVAudioPlayer` does not conform to `Sendable`, although its documentation page lists the conformance.
  `AVAudioFormat` does.
- C2. `init(contentsOfURL:)` and `init(contentsOfURL:fileTypeHint:)` were renamed to `init(contentsOf:)` and
  `init(contentsOf:fileTypeHint:)` and do not compile from Swift.
- C3. The delegate's `audioPlayerEndInterruption(_:)` and `audioPlayerEndInterruption(_:withFlags:)` are unavailable
  in Swift.

## What Nashi does (design; PROMPT.md §8, ADR-0313)

- Playback time is the session's clock: virtual when the run has no window, so the end of playback and the delegate
  call come when the clock reaches them, with no sleeping and no sound device.
- A sound device is opened only under `nashi run --audio device`; then the decoded samples are mixed with volume,
  pan, rate and loops applied. Without it nothing is opened and the public state is the same.
- The mixer is testable on samples in memory, without a device.
- Decoding is miniaudio's (`Sources/ObjCRuntime/AudioBackend/shim.h`): MP3 and WAV. Other formats (AAC among them)
  trap by name.

## Unspecified: confirm with a probe

Probes use tones written by the probe or made by free tools, short (under 2 s), with known frame counts. A probe that
waits spins the main run loop and records times in coarse steps.

WAV bytes are written by each probe. The MP3 tones are sines encoded once with the LAME library (libmp3lame) of the
development host and embedded as base64, some with and some without LAME's info tag. `deviceCurrentTime` depends on
every connected player of the process (D12), so each probe stops or releases its players before it ends.

- U1. Creation failures: missing file, empty data, text bytes, a WAV cut inside its header, a WAV cut inside its
  samples, an MP3 cut mid-frame. For each: throws or not; `NSError` domain and code.
- U2. Hint: nil; the right UTI; the other format's UTI; an unrelated or unknown string, for WAV and MP3, by URL and
  by data: succeeds, or throws which error. Also a `.mp3` file name holding WAV data without a hint.
- U3. Fresh values, for each creation way: `volume`, `pan`, `rate`, `enableRate`, `numberOfLoops`, `currentTime`,
  `isPlaying`, `delegate`, `isMeteringEnabled`, `url`, `data` (equal bytes or nil), `deviceCurrentTime`.
- U4. `duration` against frames / sample rate for mono and stereo WAV at two rates and 8-, 16-, 24-bit and float
  samples; for MP3, whether encoder delay and padding count (`duration` against the source tone's length).
- U5. `numberOfChannels` and `format` for the same inputs: `channelCount`, `sampleRate`, `commonFormat` (the file's
  sample type or float32), `isInterleaved`, `isStandard`.
- U6. `settings` and `format.settings` for the same inputs: which keys are present, their values and value types,
  whether the two dictionaries are equal. The strings of the seven key constants (record all seven).
- U7. `AVAudioCommonFormat`: the raw value of all five cases (record all), and `init(rawValue:)` outside them.
- U8. Whether `isStandard` is false for float64 and for interleaved float32 (only where U5 yields a float format).
- U9. `prepareToPlay()` answer: fresh, twice, while playing, paused, after `stop()`, after the end.
- U10. `play()`: answer; `isPlaying` and `currentTime` at once, after 0.2 s and after 0.5 s; `play()` again while
  playing (restarts or continues).
- U11. `pause()`: `currentTime` at once and 0.3 s later; the resume position; `pause()` on a fresh or stopped player.
- U12. `stop()`: `isPlaying`, `currentTime` at once and later; whether the delegate is called; `play()` afterwards.
- U13. Setting `currentTime` while stopped, paused, playing: negative, 0, inside, equal to `duration`, beyond it: the
  value read back, `isPlaying`, and whether the delegate is called.
- U14. The natural end: `isPlaying` and `currentTime` (0 or `duration`) afterwards and inside the callback; number of
  calls; the flag; thread; how long after `duration` it comes; delivery when the main run loop was not turning;
  delegate set only after `play()`; a delegate released before the end; a player released while playing.
- U15. `numberOfLoops` 1, 2, -1: `currentTime` in the second pass (restarts at 0 or accumulates), `duration`
  unchanged, when the callback comes; changing it while playing; -2.
- U16. `volume` set to -1, 2 and NaN, `pan` to -2 and 2: value read back (clamped or kept).
- U17. `setVolume`: `volume` read at once, halfway, after the fade; while not playing; duration 0 and negative;
  `pause()`, `stop()` or setting `volume` during a fade; a target outside 0...1.
- U18. `rate`: read-back of 0.25, 0.5, 2, 4, with `enableRate` false and true; whether playback time advances at the
  rate, and at 1 with `enableRate` false; `enableRate` set after `prepareToPlay()` or while playing; whether
  `duration` stays.
- U19. `play(atTime:)` with `deviceCurrentTime + 0.5`: answer, `isPlaying` and `currentTime` before the start time and
  after; with a past time, 0, a negative time; `pause()` and `stop()` before the start.
- U20. `deviceCurrentTime`: before any `play()`, while playing, paused, stopped, after the end; its rate of advance.
- U21. Metering on a constant-amplitude sine and on silence, per channel: values with metering off, before
  `updateMeters()`, while stopped and playing. A channel number that is negative or equal to `numberOfChannels` may
  end the process: probe each alone.
- U22. Whether `channelAssignments` of a fresh player on the simulator is nil (D14).
- U24. Whether a delegate conformance and nonisolated use of a player compile as declared (C1, C3).
