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
- Unrecorded, and trapping: `recordPermission`, `requestRecordPermission(_:)`, setting `audioProcessing`, unknown option
  bits and enumeration values passed to a setter, non-finite numbers, `setMode(_:)` under a long-form policy with a mode
  it excludes, a preferred input other than the built-in microphone, and `ioBufferDuration` after a new sample rate that
  no buffer duration followed.
- A change of category changes `currentRoute` without a key-value notification; only the initial delivery is recorded.
