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
- What puts the `farFieldInput` bit into `categoryOptions` is assumed, not recorded (the memo's "Not probed").
- Open, not verified against the oracle (asked in review after the probe set closed): `setCategory` with
  `farFieldInput` and `mixWithOthers`, or with `allowBluetoothHFP` and `defaultToSpeaker`, where the target traps; and
  `soloAmbient` requested with `farFieldInput` from another category, where the target answers as under the other output
  categories. The goldens ask `soloAmbient` only from `soloAmbient`, so they cannot show whether the refused request
  applies it. Each would be settled by recording the thrown code, category, mode and options of that one call.
- Open, not verified against the oracle (the probe set is closed):
  - Order dependence: `partial_setters_keep`, `set_mode_alone`, `custom_category_mode_rejected`,
    `implied_options_chat_modes`, `implied_options_ducking` and `options_accepted_output_categories` record the
    `farFieldInput` bit (262144) in `categoryOptions` because of what ran earlier in the oracle's process. By the assumed
    rule the target, running one of them alone without an activation, answers without the bit (in `partial_setters_keep`,
    9 where the golden has 262153) and it fails.
  - What sets and clears that bit, around activation, a `farFieldInput` request and a long-form policy.
  - `preferred_rate_and_buffer` leaves the granted sample rate and buffer at their lowest for later probes.
  - `farFieldInput` with further option combinations, undeclared option bits passed to a setter, and sample rates such as
    12000, 16000, 24000 and values between the recorded ones.
