<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioPlayer

`AVAudioPlayer` with `AVAudioPlayerDelegate`, for MP3 and WAV (PROMPT.md §8; ADR-0313 (1), (3)). The goldens are the oracle
run of 2026-12-23 (iOS 26.2 simulator) under `conformance/goldens/AVFAudio/AVAudioPlayer/`; a probe named below is one
of them. Where they differ from "Documented behavior", they hold.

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
player's `format` is read with (`membersTranscribed` false). Its `api-docs` entries are filed under the area
AVFAudio/AVAudioFormat, which is to transcribe the type whole. Of the audio setting keys, the seven that describe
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

## Observed behavior

### Creation

- O1. Errors are `NSOSStatusErrorDomain`: a missing file 2003334207 (`create_missing_file`); empty data -39, text
  1954115647 (`create_invalid_data`); 20 bytes of an MP3 and 12 bytes of a WAV 1685348671 (`create_mp3_cut_frame`,
  `create_wav_cut_header`).
- O2. A WAV cut inside its format chunk is made, with 0 channels and duration 0 (`create_wav_cut_header`). One cut
  inside its samples has the whole frames that are there (`create_wav_cut_samples`); an MP3 cut inside a frame has the
  whole frames before it (`create_mp3_cut_frame`).
- O3. The content decides over the hint: every hint tried, unknown ones too, leaves a WAV and an MP3 as they are
  (`hint_wav`, `hint_mp3`). A file named `.mp3` holding WAV data fails with 1685348671; one named `.wav` holding MP3
  data and one without an extension are made (`hint_misleading_extension`).
- O4. `duration` is frames / sample rate (`duration_wave_layouts`). An MP3 with LAME's info tag leaves out the
  encoder's delay and padding (0.5 s); one without counts every frame (0.648 s) (`duration_mp3_with_info_tag`,
  `duration_mp3_without_info_tag`).
- O5. Fresh values: volume 1, pan 0, rate 1, `enableRate` false, no loops, time 0, no delegate, metering off; `url` or
  `data` as made (`fresh_from_url`, `fresh_from_data`). `channelAssignments` is nil (`channel_assignments_fresh`).

### Format and settings

- O6. `format` is interleaved and not standard for every input. `commonFormat` is int16 or int32 for those WAV
  samples, float32 for 32- and 64-bit float, and `otherFormat` for 8- and 24-bit and for MP3 (`format_wave_integer`,
  `format_wave_float`, `format_mp3`).
- O7. `format.settings`: rate (Double), channels and format id (`lpcm` or `.mp3`); a WAV adds bit depth, big endian 0,
  float 0 or 1, non-interleaved 0. The player's `settings` adds `AVAudioFileTypeKey` (`WAVE` or `MPG3`) and
  `AVEncoderBitRateKey` 0 (`settings_wave_word`, `settings_wave_float`, `settings_mp3`).
- O8. Each of the seven keys is its own name (`settings_key_strings`).
- O9. Formats of one layout are equal and hash alike, of another are not (`format_equality`); the class supports secure
  coding and a decoded copy is equal (`format_coding_round_trip`).
- O10. The raw values of `AVAudioCommonFormat` are 0 to 4 in the order listed, and `init(rawValue:)` makes a value of
  any other number (`common_format_raw_values`).

### Playback

- O11. `play()` answers true and `isPlaying` is true at once; playing again keeps the position (`play_progress`,
  `play_while_playing`). `prepareToPlay()` answers true in every state tried (`prepare_fresh_twice`,
  `prepare_while_playing_and_paused`, `prepare_after_stop_and_end`).
- O12. `pause()` and `stop()` keep the position, and `play()` goes on from it (`pause_holds_position`,
  `stop_keeps_position`); on a fresh player they change nothing (`pause_and_stop_without_play`).
- O13. At the natural end `isPlaying` is false and `currentTime` 0, inside the callback too. The delegate set at that
  time is called once, on the main thread, with true; not after `stop()` (`end_state`, `end_callback`,
  `end_delegate_replaced`, `end_delegate_set_after_play`, `stop_without_delegate_call`). It is held weakly, and a
  released player calls nothing (`end_delegate_released`, `end_player_released_while_playing`). While the main run
  loop turns in a private mode the call waits, though `isPlaying` is already false (`end_while_default_mode_idle`).
- O14. A seek clamps to 0...`duration` (`seek_while_stopped`, `seek_while_paused`, `seek_while_playing`). Seeking past
  the end while playing reads `duration` at once; playback goes on, inside the sound, with no callback
  (`seek_beyond_while_playing`).
- O15. `numberOfLoops` 1 has ended and called the delegate after one pass, so it does not play twice as D10 says
  (`loops_one`); 2 is in its second pass at that time (`loops_two`). -1 and -2 play without end; 0 set while looping
  ends with the pass (`loops_negative`, `loops_cleared_while_playing`).
- O16. `volume` and `pan` read back whatever was set, NaN included (`volume_and_pan_stored`,
  `volume_and_pan_outside_range`). `setVolume(_:fadeDuration:)` makes `volume` read the target at once, playing or
  not, for any duration and target (`fade_progress`, `fade_while_stopped`, `fade_zero_and_negative_duration`,
  `fade_target_outside_range`, `fade_interrupted_by_pause`, `fade_interrupted_by_setting`).
- O17. `rate` reads back as set. It changes how fast time runs only if `enableRate` was true when the player was
  prepared (`rate_read_back`, `rate_enabled_advance`, `rate_disabled_advance`, `rate_enabled_late`).
- O18. `play(atTime:)` answers true. Ahead of the device time, `isPlaying` is true at once and the position stays until
  the time; at a past time, 0 or a negative one nothing plays (`play_at_future_time`, `play_at_past_times`); `pause()`
  and `stop()` cancel the wait (`play_at_cancelled_before_start`).
- O19. `deviceCurrentTime` is never 0: not on a fresh, stopped or ended player, unlike D12; it advances while paused
  (`device_time_states`, `device_time_after_end`, `fresh_from_data`).
- O20. Meters read -160 when metering is off, before `updateMeters()`, while stopped, and for a channel below 0 or past
  the last. Playing silence reads -120; a sine of amplitude 0.5 reads -6 for average and peak
  (`meter_disabled_and_not_updated`, `meter_silence_and_stopped`, `meter_negative_channel`,
  `meter_channel_past_last`, `meter_sine_playing`).

### Compiling

- O21. A delegate conformance and nonisolated use of a player compile (`compile_delegate_methods`,
  `compile_nonisolated_use`).

## Oracle observations that differ from the documentation

- O1. With `numberOfLoops` 1 a player ends after one pass, not the two of D10 (golden `loops_one`). How many passes
  other values give is open (U15).

## What Nashi does (design; PROMPT.md §8, ADR-0313)

- Playback time is the session's clock, the one `Date` reads; the end and the delegate call come from a timer of the
  main run loop in the default mode. `deviceCurrentTime` is that clock's reading.
- A sound device is opened only under `nashi run --audio device` (`NASHI_AUDIO=device` in the app), PulseAudio or
  ALSA; without either the player traps. The decoded samples are mixed with volume, pan, fades and loops. Without
  the option nothing is opened and the public state is the same.
- The mixer is `nashi_audio_mix` of `Sources/ObjCRuntime/AudioBackend/shim.h`, tested on samples in memory
  (`Tests/MiniaudioTests`).
- Decoding is miniaudio's: MP3 and WAV. Other formats (AAC among them) and compressed WAV trap by name.
- On a device, pan lowers the other side linearly and volume and pan are held to their ranges; a NaN volume is
  silence, a NaN pan the center. A rate other than 1 traps there, since resampling would change the pitch (D9).
- `numberOfLoops` n > 0 plays n passes: the one reading that fits O15 for 1 and 2.
- Traps, none of them a recorded end of a process: `currentTime` set to NaN; `play(atTime:)` for a later time while
  playing or waiting; `prepareToPlay()`, `play()`, `play(atTime:)`, `format` and `settings` of a player without a
  format (O2); `settings` of 64-bit float samples.

## Not probed

- How many passes `numberOfLoops` 2, 3 and 5 play: a delegate call's time on a 1 s tone would settle it.
- The meter's measure and window: a square wave, a constant level and a tone whose amplitude changes. Nashi takes the
  last 0.1 s, the peak as the largest magnitude, the average as the RMS times the root of 2, within -120...0 dB. Also
  the meters while paused, and whether volume or pan moves them.
- Playback speed for a rate outside 0.5...2 (Nashi holds it to that range) and for NaN (taken as 1).
- A `.mp3` name or `public.mp3` hint on other content; text in a `.wav` file; an MP3 that starts with neither ID3
  nor a frame; a WAV with a whole format chunk and no data chunk (made, duration 0), cut inside the chunk's header,
  or with 0 channels or rate (1685348671); a directory or unreadable file (2003334207).
- `play()` while a delayed start waits (starts at once); a new `play()` before an end's callback has come (it still
  comes); the loop count after `stop()` (starts over).
- Equality of formats that differ only in sample type (unequal).

Follow-up questions, each recorded by the public probe named (the set stays at eighty probes, so they share a probe
with the nearest behavior):

- U1, U2: directory and unreadable URLs (`create_missing_file`); text under an MP3 hint or an audio file name
  (`create_invalid_data`); an MP3 with bytes before its first frame (`create_mp3_cut_frame`); a WAV without a data
  chunk, cut in the format chunk's header, with 0 channels or rate 0, and what a player of the WAV cut inside its
  format chunk answers (`create_wav_cut_header`).
- U6: the dictionaries of a float64 WAV (`settings_wave_float`).
- U15: passes for 0, 1, 2, 3 and 5 loops, as delegate arrival times in units of a 0.12 s tone beyond the arrival for
  0 (`loops_two`). A 1 s tone does not fit the one-second limit of a probe.
- U18: speed at 0.25, 1.5, 4, 0 and -1 relative to rate 1 (`rate_enabled_advance`).
- U19: `play(atTime:)` while playing (`play_while_playing`); it and `play()` while a delayed start waits
  (`play_at_future_time`).
- U21: square, constant and stepped tones, volume 0.5, pan -1 (`meter_sine_playing`); meters while paused
  (`meter_silence_and_stopped`).
