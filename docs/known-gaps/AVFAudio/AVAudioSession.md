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
- `compile_route_selection`, `domain_route_selection` and `route_selection_selector_answered` import `AVKit`, a module Nashi lacks, because the
  oracle does not find `AVAudioSession.RouteSelection` or `prepareRouteSelectionForPlayback` through `AVFAudio` alone.
- The simulator ends the process on a policy of `independent` and on preparing a route selection; no probe records what
  either call returns.
