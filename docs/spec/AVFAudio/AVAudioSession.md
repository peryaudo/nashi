<!-- SPDX-License-Identifier: Apache-2.0 -->
# AVFAudio/AVAudioSession

Spec memo for `AVAudioSession` as a value: one shared object that holds what the app asked for (category, mode, policy,
options, preferences, activation) and answers about a route that no sound device backs. Nothing is heard and no hardware
event arrives.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`S` stands for `https://developer.apple.com/documentation/avfaudio/avaudiosession`, `F` for
`https://developer.apple.com/documentation/avfaudio`, `C` for
`https://developer.apple.com/documentation/coreaudiotypes`.

| Tag | Page |
|---|---|
| [session] | S |
| [shared] | S/sharedinstance() |
| [category] | S/category-swift.struct and its members |
| [mode] | S/mode-swift.struct and its members |
| [options] | S/categoryoptions-swift.struct and its members |
| [policy] | S/routesharingpolicy-swift.enum |
| [set] | S/setcategory(_:), S/setcategory(_:options:), S/setcategory(_:mode:options:), S/setcategory(_:mode:policy:options:), S/setmode(_:) |
| [active] | S/setactive(_:options:), S/setactiveoptions |
| [error] | C/avaudiosession/errorcode and its cases |
| [props] | the page of the property named, S/<name> |
| [routing] | F/audio-routing, F/avaudiosessionroutedescription, F/avaudiosessionportdescription, F/avaudiosessiondatasourcedescription, F/avaudiosessionchanneldescription and their members |
| [interrupt] | S/interruptionnotification, F/handling-audio-interruptions, S/interruptiontype, S/interruptionoptions, S/interruptionreason, F/avaudiosessioninterruption*key |
| [route-change] | S/routechangenotification, S/routechangereason, F/responding-to-audio-route-changes, F/avaudiosessionroutechange*key |
| [media] | S/mediaserviceswereresetnotification, S/mediaserviceswerelostnotification |
| [other-notes] | the pages of the other notifications and keys named below |

Each member's own page is the `url` of its entry in `api-docs/AVFAudio.json`.

## Scope

All of `AVAudioSession`, its nested types, the route, port, data source, channel and capability classes, the two top-level
option sets, the error codes and the global `userInfo` keys are transcribed. The oracle is iOS 26.2. Entries introduced
later (the activation and deactivation methods with completion handlers, the lifecycle notifications, messages and context
types of iOS 27, `Port.mediaDeviceExtension`) and entries iOS does not have (the delegate protocol, the current-hardware
properties, `setActive(_:withFlags:)`, the spatial experience types, the Now Playing candidacy) are listed and not
declared. `AVAudioChannelLayout` is declared as a name without members, because one property needs the type.
`AudioChannelLabel` (`UInt32`), `AVAudioInteger` (`Int`) and `AVAudioSession.ErrorCode` are documented under
CoreAudioTypes; Nashi has no such module and declares them in `AVFAudio`.

## Documented behavior

### The session and its configuration

- D1. `sharedInstance()` returns the one shared session [shared]; the class is a singleton [session].
- D2. Before the app configures anything, the session allows playback and not recording, and its audio silences other
  background audio [session]. The default category is `soloAmbient` [category] and the default mode `default` [props].
- D3. There are the categories `ambient`, `soloAmbient`, `playback`, `record`, `playAndRecord`, `multiRoute`, and the
  deprecated `audioProcessing` [category]. `playback`, `playAndRecord`, `soloAmbient` are nonmixable unless an option says
  otherwise; `ambient` mixes [category].
- D4. `category`, `mode`, `categoryOptions` and `routeSharingPolicy` report the current configuration [props]. The setters
  throw [set]. Setting while the session is active changes the route at once [set].
- D5. `availableCategories` and `availableModes` list what the device supports; not every device supports each one, for
  instance `record` needs audio input [props].
- D6. A mode that the category does not support results in default mode behavior [mode]. Stated restrictions:
  `gameChat` only with `playAndRecord`; `moviePlayback` and `shortFormVideo` only with `playback`; `videoRecording` with
  `record` or `playAndRecord`; `measurement` with `playback`, `record` or `playAndRecord`; `voiceChat` with
  `playAndRecord`; `videoChat` with `playAndRecord` or `record`; `dualRoute` only with `multiRoute` and it requires
  `allowBluetoothHFP`; `default` with every category [mode].
- D7. An option that the category does not support makes the setter throw [set]. Allowed [options]: `mixWithOthers`,
  `duckOthers`, `interruptSpokenAudioAndMixWithOthers` with `playAndRecord`, `playback`, `multiRoute`;
  `defaultToSpeaker` with `playAndRecord`; `allowBluetoothHFP` with `record`, `playAndRecord`; `allowAirPlay` set
  explicitly only with `playAndRecord`; `overrideMutedMicrophoneInterruption` only with a category that has input;
  `farFieldInput` with input categories and only together with `allowBluetoothHFP`; `bluetoothHighQualityRecording` only
  in default mode.
- D8. Implied options [options] [mode]: `duckOthers` and `interruptSpokenAudioAndMixWithOthers` also set
  `mixWithOthers`; `ambient` sets `mixWithOthers` by itself; `record` and `multiRoute` clear `allowAirPlay` and
  `allowBluetoothA2DP`; `videoChat` applies `allowBluetoothHFP` and `defaultToSpeaker`; `voiceChat` applies
  `allowBluetoothHFP`. Only a change of category resets `defaultToSpeaker`.
- D9. Route sharing policies are `default`, `longFormAudio`, `longFormVideo`, `independent`; an app should not set
  `independent` [policy]. Options go only with the default policy; with a long-form policy the category `playback` and the
  modes `default`, `moviePlayback`, `spokenAudio` can be used [set].
- D10. `allowHapticsAndSystemSoundsDuringRecording` and `supportsMultichannelContent` start false;
  `prefersInterruptionOnRouteDisconnect` starts true; output mute starts false [props]. Each has a throwing setter.

### Activation and errors

- D11. `setActive(_:options:)` activates or deactivates and throws on failure [active]. `notifyOthersOnDeactivation` is
  only for deactivation [active].
- D12. Activation fails when a session of higher priority, such as a call, holds audio and neither mixes; activating
  `record` or `playAndRecord` during another app's call fails with `insufficientPriority`. Deactivating while audio
  objects run stops them, leaves the session inactive and reports `isBusy` [active].
- D13. Error meanings [error]: `badParam` illegal property value; `incompatibleCategory` operation not supported by the
  category (the documented example is `setPreferredInputNumberOfChannels(_:)` under `playback`); `sessionNotActive`;
  `cannotInterruptOthers` activation of a nonmixable session in the background; `cannotStartPlaying`,
  `cannotStartRecording`, `expiredSession`, `insufficientPriority`, `isBusy`, `mediaServicesFailed`,
  `missingEntitlement`, `resourceNotAvailable`, `siriIsRecording`, `unspecified`, `none` (success).
- D14. A requested channel count below 1 or above the maximum for the route is an error [props]. Input gain is 0.0 to 1.0
  and `isInputGainSettable` is to be checked first [props].

### Route, hardware values and preferences

- D15. `currentRoute` describes the current inputs and outputs as port descriptions; apps do not create route
  descriptions [routing]. A port has a type, a name, a UID, channels, data sources and flags; a channel has a name, a
  number, a label and its port's UID [routing].
- D16. `availableInputs` depends on category and mode; under `playback` it is empty [props].
- D17. `preferredInput` is nil until set or when the preferred port is gone; `setPreferredInput(_:)` takes an entry of
  `availableInputs`, after category and mode are set and the session is active [props].
- D18. `outputVolume` is the system volume, 0.0 to 1.0, set only by the person [props].
- D19. `preferredSampleRate` and `preferredIOBufferDuration` report what was set and may be set before or after
  activation; `sampleRate` and `ioBufferDuration` report the actual values [props]. The channel-count preferences and
  data source preferences are set after category, mode and activation [props] [routing].
- D20. `overrideOutputAudioPort(.speaker)` is valid for `playAndRecord` only and lasts until the route changes or
  `.none` is set [props].
- D21. `secondaryAudioShouldBeSilencedHint` says another app's nonmixable audio plays; `isOtherAudioPlaying` says any
  other audio plays [props].
- D22. `inputDataSource(s)` and `outputDataSource(s)` are nil when the sources cannot be switched [props].
- D23. `recordPermission` (deprecated) is `undetermined`, `denied` or `granted`; `requestRecordPermission(_:)` prompts the
  person if undetermined and ends an app that lacks the microphone usage string [props].
- D24. `renderingMode` is `notApplicable` unless an AirPlay or car route plays through the player classes with an active
  session; `supportedOutputChannelLayouts` is then empty [props].
- D25. The data source, port and channel objects and the capability classes have no public initializer [routing].

### Notifications and `userInfo`

| Notification | `userInfo` | Thread |
|---|---|---|
| `interruptionNotification` | `AVAudioSessionInterruptionTypeKey`: unsigned number of an `InterruptionType`; when ended, `AVAudioSessionInterruptionOptionKey`: unsigned number of `InterruptionOptions`; `AVAudioSessionInterruptionReasonKey`; deprecated `AVAudioSessionInterruptionWasSuspendedKey`: Boolean number, on a begin caused by suspension [interrupt] | main |
| `routeChangeNotification` | `AVAudioSessionRouteChangeReasonKey`: unsigned number of a `RouteChangeReason`; `AVAudioSessionRouteChangePreviousRouteKey`: the earlier `AVAudioSessionRouteDescription` [route-change] | a secondary thread |
| `mediaServicesWereLostNotification`, `mediaServicesWereResetNotification` | none [media] | main |
| `silenceSecondaryAudioHintNotification` | `AVAudioSessionSilenceSecondaryAudioHintTypeKey`: number of a `SilenceSecondaryAudioHintType`; only to foreground apps with an active session [other-notes] | main |
| `spatialPlaybackCapabilitiesChangedNotification` | `AVAudioSessionSpatialAudioEnabledKey` [other-notes] | not stated |
| `renderingModeChangeNotification` | key `AVAudioSessionRenderingModeNewRenderingModeKey`: integer mode [other-notes] | not stated |
| `renderingCapabilitiesChangeNotification` | not stated | not stated |
| `microphoneInjectionCapabilitiesChangeNotification` | `AVAudioSessionMicrophoneInjectionIsAvailableKey`: Boolean number [other-notes] | not stated |
| `outputMuteStateChangeNotification` | `muteStateKey`: Boolean number [other-notes] | not stated |
| `userIntentToUnmuteOutputNotification` | not stated [other-notes] | not stated |
| `availableInputsChangeNotification` | none [other-notes] | not stated |

The system deactivates the session of a suspended app and delivers an interruption on return [interrupt]. After a media
services reset the app configures the session again; observers need not register again [media].

## Recorded values

What the oracle answers where no rule is involved; the probe that records each is named.

- D26. Without a sound device: output volume 0.6, latencies 0.0001 s, one input and two output channels of a maximum of
  two each, input available, gain not settable, no other audio and no hint to silence, no output channel layouts, and
  neither echo-cancelled input nor microphone injection available or enabled (`a_fresh_hardware`,
  `hardware_values_active_input`, `a_fresh_preferences`, `flag_setters_active_record`).
- D27. No port has channels, data sources, a Bluetooth microphone extension, voice processing or spatial audio, and the
  session's data source lists and selections are nil (`a_fresh_route`, `route_ports_play_and_record_active`,
  `route_ports_playback_active`).
- D28. The strings of `muteStateKey` and of the global `userInfo` keys are those of `domain_notification_names_keys`.
- D29. Every activation and deactivation succeeds, whatever the options (`activation_playback`, `activation_input`,
  `activation_options_passed`).

## Domains to record whole

No rule generates these; the probes record every member (R68):

- the raw value of every case of `ErrorCode`, `InterruptionType`, `InterruptionReason`, `RouteChangeReason`,
  `SilenceSecondaryAudioHintType`, `PortOverride`, `IOType`, `PromptStyle`, `RecordPermission`, `RenderingMode`,
  `RouteSelection`, `RouteSharingPolicy` (and `longForm`), `StereoOrientation`, `MicrophoneInjectionMode`;
- the bits of every member of `CategoryOptions`, `InterruptionOptions`, `SetActiveOptions`, and the two deprecated
  `Int` flag constants;
- the raw string of every `Category`, `Mode`, `Port`, `Orientation`, `Location`, `PolarPattern` constant;
- the string of every declared notification name and `userInfo` key.

## Unspecified: confirm with a probe

The questions the probes were written for. "Oracle findings" below states the answers and the probes that show them;
what it does not mention is still open.

- U1. The domains above. Among them whether `allowBluetooth` equals `allowBluetoothHFP`, and whether `init?(rawValue:)` of
  an undeclared number gives nil or a value, per enum.
- U2. A fresh app's `category`, `mode`, `categoryOptions` (empty, or with bits), `routeSharingPolicy`,
  `preferredSampleRate` and `preferredIOBufferDuration` (0 or a device value), the preferred channel counts,
  `preferredInput`, `promptStyle`, `recordPermission`, `prefersNoInterruptionsFromSystemAlerts`,
  `prefersEchoCancelledInput`, `preferredInputOrientation`, `preferredMicrophoneInjectionMode`.
- U3. Whether `sharedInstance()` returns the identical object each time.
- U4. For each category, what `categoryOptions` reads back after setting it with no options: the implied bits of D8
  present or not. The same after `videoChat`, `voiceChat`, `duckOthers`.
- U5. For an option the category does not allow (D7): a throw or silent success; the thrown error's domain, code and
  `userInfo`; whether category, mode and options then stay as before.
- U6. For a mode the category does not allow (D6): a throw, or success with `mode` reading the asked or the default mode.
- U7. What `setCategory(_:)`, `setCategory(_:options:)` and `setMode(_:)` do to the parts they do not name (mode after a
  category change; options after `setMode`; policy after a setter without one).
- U8. A custom `Category(rawValue:)` or `Mode(rawValue:)` that names nothing: throw and code.
- U9. Long-form policy with a category, mode or option D9 excludes; setting `independent`.
- U10. Activation in each category: success or error; a second activation; deactivation of a session never activated;
  `notifyOthersOnDeactivation` passed with activation.
- U11. `currentRoute` for each category, before and after activation: the number of inputs and outputs, each port's type,
  name, UID, channels (name, number, label), data sources and flags; whether two reads give equal or identical objects.
- U12. `outputVolume`, `sampleRate`, `ioBufferDuration`, the latencies, the current and maximum channel counts,
  `inputGain`, `isInputGainSettable`, `isInputAvailable`, `availableInputs`, `availableCategories` and `availableModes`
  with their order, inactive and active. The simulator takes some of these from its host Mac; a probe that reads the same
  twice, on separate runs, tells a fixed value from a host value.
- U13. Each setter of a preference (sample rate, buffer duration, channel counts including 0 and above the maximum, input
  gain outside 0 to 1, preferred input nil or an input port, data sources nil, haptics, multichannel, no system alerts,
  route-disconnect, echo cancellation, output mute, aggregated I/O, microphone injection, input orientation, output
  override under a category other than `playAndRecord`): throw and code, or what the matching property reads afterwards,
  inactive and active.
- U14. `secondaryAudioShouldBeSilencedHint`, `isOtherAudioPlaying`, `renderingMode`, `supportedOutputChannelLayouts`,
  `isEchoCancelledInputAvailable`, `isMicrophoneInjectionAvailable`.
- U15. Which configuration calls post `routeChangeNotification` in a run without hardware events (a category change;
  activation; output override; none), the reason, the previous route, the posting thread, the notification's `object`, and
  whether delivery has happened when the call returns. A probe observes for a bounded time and records that none came.
- U16. Whether `interruptionNotification` or a media services notification is ever posted by a configuration or
  activation call of one app (expected: a bounded wait tells).
- U17. The `description` of the session, route and port objects is not asked; it is not part of the value.
- U18. Whether `outputVolume`, `category`, `currentRoute` and the other properties documented as observable deliver an
  initial key-value observation.

## Not probed

- Interruptions, route changes by hardware, media services resets, and the `userInfo` values they carry: they need a
  hardware or system event, which no probe waits for. Their names, keys and raw values are covered by the domains above.
- `requestRecordPermission(_:)` and `prepareRouteSelectionForPlayback` with a long-form video policy may show a system
  prompt that no run answers.
- What puts the far-field bit into `categoryOptions`. In a session never activated no call of `a_fresh_route` sets it,
  while goldens of the same calls, recorded later in the oracle's process, read it. No rule is taken: Nashi reads back
  the options asked for. The probes that configure the session leave the bit out of their records. Settled by reading `categoryOptions` before and after
  `setActive(true)`, after deactivation, around a `farFieldInput` request and under a long-form policy, each in a process
  of its own.
- What a preferred sample rate between the recorded grants gets, such as 12000, 16000 and 24000. Taken: the highest of
  the usual hardware rates 8000, 11025, 12000, 16000, 22050, 24000, 32000, 44100, 48000 and 96000 at or below the request,
  and 8000 below them all. It fits every recording of `preferred_rate_and_buffer`; that the route grants 12000, 16000
  and 24000 is assumed. Settled by each rate set alone.
- `farFieldInput` with options other than `allowBluetoothHFP` alone, and on `soloAmbient` whether the rest of a refused
  request is applied (taken as under the other output categories).

## Probing a shared object

The probes of a request run in one process and the session is a singleton. The values of an unconfigured session are
recorded only by the `a_fresh_*` probes, which sort before every probe that configures it. Every other probe restores
what it changes: it deactivates, returns to `soloAmbient` with the default mode and policy and no options, and writes
back the preferences and flags it set. A fresh value therefore holds only for a process in which nothing has configured
the session.

That restoring does not give back all of the standing state, so some records depend on which probes ran earlier in the
process:

- The far-field bit of `categoryOptions` is neither restored nor controlled by any probe. The probes that record
  `categoryOptions` after configuring the session therefore leave it out; `a_fresh_route` and `a_fresh_configuration`
  record it, in a session nothing has configured before them.
- Writing back a preferred sample rate and buffer duration of 0 restores the preferences only. 0 is itself a request,
  granted as the lowest rate and the shortest buffer (`preferred_rate_and_buffer`, `rate_zero` and `duration_zero`), so
  probes that run later read those granted values, not 48000 Hz and 480 frames. Requesting 48000 and the standing buffer
  duration before returning would restore them; the preferences would then not read 0 again.

## Oracle findings

First run, iOS 26.2, with `import AVFAudio` alone:

- `AVAudioSession.RouteSelection` and `prepareRouteSelectionForPlayback` were not found. Their probes now import `AVKit`
  too, a module Nashi lacks.
- `AVAudioSessionDeactivationOptions` was not found; it is not asked and needs no declaration. Its page states platforms
  without a version (https://developer.apple.com/documentation/avfaudio/avaudiosessiondeactivationoptions). `api-docs`
  records iOS 27.0, the version of its one constant and of `deactivate(options:completionHandler:)`, which takes it.
- `AVAudioSessionInterruptionFlags_ShouldResume` and `AVAudioSessionSetActiveFlags_NotifyOthersOnDeactivation` are
  unavailable in Swift; they need no declaration.
- Probes that recorded whole matrices of modes, or of options with input categories, did not agree between runs. The
  cause is not known. Their replacements record only the outcome of each setting.

Answers, iOS 26.2 (the probe that records each is named):

- U1: `domain_error_codes`, `domain_event_enum_values`, `domain_setting_enum_values`, `domain_option_bits`,
  `domain_port_strings`, `domain_category_mode_strings` and `domain_notification_names_keys` record the values;
  `allowBluetooth` equals `allowBluetoothHFP`. Every enumeration's `init?(rawValue:)` keeps an undeclared number
  (`domain_raw_values_undeclared`).
- U2: `a_fresh_configuration`, `a_fresh_preferences`. U3, U11: one session; each read of the route makes equal, not
  identical, objects (`shared_identity`).
- U4, contradicting D8: `ambient` does not report `mixWithOthers`, and the chat modes add no option
  (`category_each_readback`, `implied_options_chat_modes`). `duckOthers` reports `mixWithOthers` too
  (`implied_options_ducking`).
- The bit of `farFieldInput` (262144) has read in `categoryOptions` after some configurations although nothing asked
  for it, depending on what ran earlier in the process; what sets it is not known.
- U5, contradicting D7: every option but `farFieldInput` is accepted in every category, and
  `bluetoothHighQualityRecording` is never read back. `farFieldInput` throws -50 in `NSOSStatusErrorDomain`. Alone it
  applies the category first under `ambient`, `playback` and `playAndRecord` but not `record` or `multiRoute`; with
  `allowBluetoothHFP` it applies the category and that option under `playAndRecord` and `multiRoute` only
  (`options_accepted_output_categories`, `option_outcome_with_input`).
- U6, contradicting D6: every mode is accepted in every category and reads back (`mode_outcome_with_input`,
  `mode_outcome_without_input`). `gameChat` is missing from `availableModes`.
- U7: `setCategory(_:)` and `setCategory(_:options:)` keep the mode; `setMode(_:)` keeps the options
  (`partial_setters_keep`, `set_mode_alone`).
- U8: a name that is no category or mode throws -50 and changes nothing (`custom_category_mode_rejected`).
- U9: long-form policies take `playback` with `default`, `moviePlayback` or `spokenAudio` and no option, but
  `setMode(_:)` under one also takes `measurement` and `voiceChat` (`long_form_policy`).
- U10: every activation and deactivation succeeds (`activation_playback`, `activation_input`, `activation_options_passed`).
- U11, U12, contradicting D16: the built-in microphone is an available input in every category
  (`available_inputs_by_category`, `a_fresh_route`, `route_types_by_category`, `a_fresh_hardware`).
- U13, contradicting D14 and D20: channel counts and input gains out of range are kept without an error, a negative output
  count reading as unsigned 32-bit; the output override succeeds under `playback`
  (`preferred_channels_active`, `input_gain_range`, `output_override`).
- The granted rate is one of the hardware's: 44000 gets 32000 and 88200 gets 48000. The buffer is 480 frames until a
  duration is set, then the largest power of two of frames from 32 to 4096 that the duration holds at the rate then
  granted; a later rate keeps the frames (`preferred_rate_and_buffer`).
- A fresh `recordPermission` is `undetermined` (`a_fresh_preferences`).
- U15, U16: no notification follows a configuration or activation call (`route_change_on_category`,
  `route_change_on_activation_and_override`, `interruption_and_media_absent`).
- U18: `outputVolume` and `currentRoute` deliver an initial observation, and a category change that changes the route
  reaches no observer of `currentRoute` (`observation_initial_delivery`).

## Ended the process

- `setCategory(_:mode:policy:options:)` on the shared `AVAudioSession`, in `soloAmbient` with the default mode and
  policy, with `playback`, mode `default`, no options and policy `independent`: an uncaught
  `RouteSharingPolicyException`. Precondition observed: the policy passed is `independent`. The same call with
  `longFormAudio` or `longFormVideo` returns or throws (`long_form_policy`).
- `prepareRouteSelectionForPlayback(completionHandler:)` on the shared `AVAudioSession`, never configured by that probe,
  default policy: `NSInvalidArgumentException`, the object does not recognize the selector, although the probe imported
  `AVKit`. Precondition: none can be given beyond the simulator of iOS 26.2. `route_selection_selector_answered` stops
  one step short and `domain_route_selection` records the result type's values.

## Decisions

- K1. The target keeps the session's configuration in memory and opens no sound device; what a fresh session answers, what
  each setter accepts and throws, and the route and hardware values are those the goldens record. Where a value comes from
  the oracle's host, the implementer takes the recorded one, and any member with no record stays a trap.
- K2. The target posts a notification only where a golden shows the call that posts it.
- K3. The imported C enumerations are structs, as `UITextField.BorderStyle` is, to keep undeclared raw values.
