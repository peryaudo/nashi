<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioSession: known gaps

- Entries newer than the oracle's iOS 26.2 are in `api-docs/AVFAudio.json` and not declared: `activate`, `deactivate`,
  the lifecycle notifications, their keys, messages, context types and enumerations, `Port.mediaDeviceExtension`.
- Entries iOS does not have are listed with `"iOS": null` and not declared (delegate protocol, current-hardware
  properties, spatial experience types, `isNowPlayingCandidate`, `sceneWasBackgrounded`).
- `AVAudioChannelLayout` is a name without members, so `supportedOutputChannelLayouts` can only be empty. Its members are
  not transcribed.
- `AudioChannelLabel` values are those of CoreAudioTypes, which is not transcribed; only the type is declared.
- The domain string and `userInfo` of thrown errors have no documentation page; only what a golden records is implemented.
- No hardware exists, so interruptions, hardware route changes, media services resets, silence hints and capability
  changes are never posted.
- Microphone capture and its permission prompt are not provided.
- Three public probes stay failing, `compile_route_selection`, `domain_route_selection` and
  `route_selection_selector_answered`: each imports `AVKit`, a module the target lacks, because the oracle does not find
  `AVAudioSession.RouteSelection` or `prepareRouteSelectionForPlayback` through `AVFAudio` alone.
- The simulator ends the process on a policy of `independent` and on preparing a route selection; no probe records what
  either call returns.
- The imported C enumerations are structs, so that any raw value makes one. A `switch` over one needs a `default:` case;
  `@unknown default:`, which Apple's enumerations accept, does not compile.
- `AVAudioSessionDeactivationOptions` and the two `Int` flag constants are not declared: Swift on iOS 26.2 does not have
  them.
- Trapping, with no public golden: `requestRecordPermission(_:)`, setting `audioProcessing`, unknown option bits and
  enumeration values passed to a setter, non-finite numbers, `farFieldInput` with any option but `allowBluetoothHFP`
  alone, and a preferred input other than the built-in microphone.
- Open, not verified against the oracle (asked in review after the probe set closed): `setCategory` with
  `farFieldInput` and `mixWithOthers`, or with `allowBluetoothHFP` and `defaultToSpeaker`, where the target traps; and
  `soloAmbient` requested with `farFieldInput` from another category, where the target answers as under the other output
  categories. The goldens ask `soloAmbient` only from `soloAmbient`, so they cannot show whether the refused request
  applies it. Each would be settled by recording the thrown code, category, mode and options of that one call.
- Open, not verified against the oracle (the probe set is closed):
  - The sample rate granted to a request no golden shows, such as 12000, 16000 or 24000: the target grants the highest
    usual hardware rate at or below it (the memo's "Not probed").
  - `preferred_rate_and_buffer` leaves the granted sample rate and buffer at their lowest for later probes.
  - `farFieldInput` with further option combinations, and undeclared option bits passed to a setter.

## Public probes left failing

Besides the three that import `AVKit`, seven stay failing, because no recorded rule gives their values and a rule fitted
to them would be a guess (PROMPT.md, "When no rule explains the recordings").

The bit of `farFieldInput` (262144) in `categoryOptions`: the calls these probes make leave it clear in the session
`a_fresh_route` records, so the oracle's process set it by something no golden isolates. The target reads back the
options asked for. Settled by reading `categoryOptions` around activation, a `farFieldInput` request and a long-form
setting, each in a process of its own.

| Probe | The oracle records | The target gives |
|---|---|---|
| `custom_category_mode_rejected` | 262144 after the refused calls | 0 |
| `implied_options_chat_modes` | 262144 for each chat mode and after `default` | 0 |
| `implied_options_ducking` | 262147, 262161, 262145, then 262144 after each | 3, 17, 1, then 0 |
| `partial_setters_keep` | 262153, 262147, 262144, 262144 | 9, 3, 0, 0 |
| `set_mode_alone` | 262144, 262145, 262145 | 0, 1, 1 |
| `options_accepted_output_categories` | each options value with 262144 added | the value without it |
| `output_override` | 262144 after the speaker override | 0 |

## Disputed probe findings, open

### Disputed probe finding 595efdc5fae3a50c

What sets or clears bit 262144 of `AVAudioSession.categoryOptions` is unverified.

- The oracle records: in `a_fresh_route`, in a session never activated, the bit is clear after `setCategory` with a
  non-default mode and no options or with options, `setMode` to a non-default mode, `overrideOutputAudioPort(.speaker)`,
  `setCategory(.multiRoute)`, a long-form policy, and each return to `soloAmbient` with no options. The seven probes in
  the table above record it set.
- The target gives: the options asked for, without the bit, after every one of those calls.
- A recording that could settle it: `categoryOptions` after each of those calls, `setActive(true)`, deactivation and a
  `farFieldInput` request, each alone in a fresh process, and again after returning to `soloAmbient` with no options.

### Disputed probe finding 58fa178b0c2adc45

`AVAudioSession.sampleRate` and `ioBufferDuration` are unverified for preferred values no golden shows, such as 12000,
16000 or 24000 Hz, and further preferred buffer durations.

- The oracle records (`preferred_rate_and_buffer`): requests of 8000, 11025, 22050, 32000, 44100, 48000 and 96000 are
  granted as asked, 44000 gets 32000 and 88200 gets 48000; the buffer is 480 frames until a duration is set, then a power
  of two of frames from 32 to 4096, which a later rate keeps.
- The target gives: those values, and for any other request the highest usual hardware rate at or below it, so 12000,
  16000 and 24000 are granted as asked (with no duration set, buffers of 0.04, 0.03 and 0.02 s). A further duration gets
  the largest such power of two of frames it holds.
- A recording that could settle it: `sampleRate` and `ioBufferDuration` after 12000, 16000 and 24000 each set alone, and
  after further preferred durations, each before and after a new preferred rate.
