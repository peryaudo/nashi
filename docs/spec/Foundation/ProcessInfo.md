<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/ProcessInfo

Spec memo for the class `ProcessInfo`: the shared agent (`processInfo`), the process's
arguments, environment, name and identifier, `globallyUniqueString`, the members that say on
which platform an iOS app runs, the host name and operating system version members, the
structure `OperatingSystemVersion`, the processor and memory counts, `systemUptime`, the thermal
state and Low Power Mode with their two notification names, and activities with
`ProcessInfo.ActivityOptions` (PROMPT.md §7.6 steps 2 and 3). Every statement under "Documented
behavior" is an own-words summary of the cited page; nothing is quoted. "Unspecified" marks what
no source says; each item names the inputs that make the open answers differ and what tells them
apart. The oracle results below are from the public goldens.

The goal of the area restricts its probes to what is the same from one run to the next. Most of
the class reports facts of the process and the machine (the identifier, the host, the counts,
the uptime, the environment of the simulator, which holds the paths of the device's container),
which differ between runs or between oracle hosts. The probes therefore record relations between
values (the identifier equals what the C library says, two strings differ, a count is at least
another) and the shapes of strings, and record a value itself only where it is fixed by the
runtime (the operating system version of the pinned simulator runtime), by the SDK (raw values,
notification names), or by the inputs of the probe.

## Sources

- The class and its topic groups:
  https://developer.apple.com/documentation/foundation/processinfo
- The shared agent: https://developer.apple.com/documentation/foundation/processinfo/processinfo
- Process information:
  https://developer.apple.com/documentation/foundation/processinfo/arguments,
  .../processinfo/environment, .../processinfo/globallyuniquestring,
  .../processinfo/processidentifier, .../processinfo/processname,
  .../processinfo/ismaccatalystapp, .../processinfo/isiosapponmac,
  .../processinfo/isiosapponvision
- User information (macOS only): .../processinfo/username, .../processinfo/fullusername
- Sudden and automatic termination (macOS only): .../processinfo/disablesuddentermination(),
  .../processinfo/enablesuddentermination(), .../processinfo/disableautomatictermination(_:),
  .../processinfo/enableautomatictermination(_:),
  .../processinfo/automaticterminationsupportenabled
- Apple's OSS implementation of the string and the user name (swift-foundation, read 2026-12-13):
  https://github.com/swiftlang/swift-foundation/blob/main/Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift
- Host: .../processinfo/hostname, .../processinfo/operatingsystemversionstring,
  .../processinfo/operatingsystemversion, .../processinfo/isoperatingsystematleast(_:),
  .../processinfo/operatingsystem(), .../processinfo/operatingsystemname()
- The version structure: https://developer.apple.com/documentation/foundation/operatingsystemversion,
  .../operatingsystemversion/init(), .../operatingsystemversion/init(majorversion:minorversion:patchversion:),
  .../operatingsystemversion/majorversion, .../minorversion, .../patchversion
- Machine: .../processinfo/processorcount, .../processinfo/activeprocessorcount,
  .../processinfo/physicalmemory, .../processinfo/systemuptime
- Activities: .../processinfo/beginactivity(options:reason:), .../processinfo/endactivity(_:),
  .../processinfo/performactivity(options:reason:using:),
  .../processinfo/performexpiringactivity(withreason:using:),
  .../processinfo/activityoptions and the pages of its eleven constants and of `init(rawValue:)`
  below it
- Thermal state and power: .../processinfo/thermalstate-swift.property,
  .../processinfo/thermalstate-swift.enum with its four cases and `init(rawValue:)`,
  .../processinfo/islowpowermodeenabled, .../processinfo/thermalstatedidchangenotification,
  https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nsprocessinfopowerstatedidchange
- Device and performance queries: .../processinfo/isdevicecertified(for:),
  .../processinfo/hasperformanceprofile(_:)
- Typed notifications: .../processinfo/powerstatedidchangemessage,
  .../processinfo/powerstatedidchangemessage/init(), .../processinfo/thermalstatedidchangemessage,
  .../processinfo/thermalstatedidchangemessage/init(), .../notificationcenter/asyncmessage

(`...` stands for `https://developer.apple.com/documentation/foundation`.) The pinned target is
iOS 26.2; availability below is what the pages state.

## Scope

### The declarations

`api-docs/Foundation.json` holds 103 entries of the area: the class with the eight conformances
the page lists (it inherits from `NSObject`, and conforms to `CVarArg`,
`CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
`NSObjectProtocol`, `Sendable`, `SendableMetatype`), its members, `OperatingSystemVersion`, the
nested `ActivityOptions`, `ThermalState`, `PowerStateDidChangeMessage` and
`ThermalStateDidChangeMessage`, and `NSNotification.Name.NSProcessInfoPowerStateDidChange`.
Four of them are the Objective-C spelling of the version structure: `NSOperatingSystemVersion` and
its `majorVersion`, `minorVersion` and `patchVersion`, as the Objective-C variant of the
structure's pages declares them. Their compile probes are those of the Swift spelling, the same
type.

The class entry carries the area `Foundation/ProcessInfo` along with its 102 member and
related entries and names the compile probe `Foundation/ProcessInfo/compile_class_ProcessInfo`,
whose oracle golden records `compiled: true`. The current documented members have entries
and compile probes (ADR-0186), including the ten compile probes described below whose oracle
goldens all record `compiled: true`.

Seven members are macOS only; their entries say iOS lacks them (`availability.iOS` null):
`userName`, `fullUserName`, `disableSuddenTermination()`, `enableSuddenTermination()`,
`disableAutomaticTermination(_:)`, `enableAutomaticTermination(_:)`,
`automaticTerminationSupportEnabled`. `performExpiringActivity(withReason:using:)` is the
reverse: every platform but macOS.

`operatingSystem()` and `operatingSystemName()` are deprecated since iOS 8.0.
`isMacCatalystApp` is from iOS 13.0, `isiOSAppOnMac` from 14.0, `isiOSAppOnVision` from 26.1,
`operatingSystemVersion` and `isOperatingSystemAtLeast(_:)` from 8.0, `systemUptime` from 4.0,
activities and their options from 7.0 (`userInteractive`, `trackingEnabled` and
`animationTrackingEnabled` from 16.0), `performExpiringActivity` from 8.2, `isLowPowerModeEnabled`
and its notification from 9.0, the thermal state, its enumeration and notification from 11.0.
The device and performance queries are from iOS 18.0 and the typed messages from 26.0.

### What Nashi declares

The target re-exports the vendored ProcessInfo and OperatingSystemVersion. The former
inherits from NSObject, retains a shared process agent, and exposes the live environment and
original command-line arguments. The latter has mutable version components as documented.
The Foundation extension supplies the iOS flags, thermal and power properties, notifications
and activity APIs, including the deprecated operating system queries (O5). It also declares the
two payload-free message structures with public initializers and Sendable conformances.

### Compile probes and target dependencies

The documented signatures of `isDeviceCertified(for:)` and `hasPerformanceProfile(_:)`
take `NSDeviceCertification` and `NSProcessPerformanceProfile`, respectively, and both return
`Bool`. `compile_isDeviceCertified` and `compile_hasPerformanceProfile` type-check these methods
with their full argument labels and function types. The parameter types belong to Metal, a
module absent from the target, so these compile probes wait for that module (see the known gaps).

Both nested message structures have a documented `init()` and conform to
`NotificationCenter.AsyncMessage`, `Sendable` and `SendableMetatype`. Separate compile probes
check the type, initializer, Sendable conformances, and AsyncMessage conformance with `ProcessInfo`
as its subject for each structure. The AsyncMessage probes wait for the protocol in the
NotificationCenter area, which lacks the typed message API. The structures, their initializers
and the Sendable conformances are declared in this area; the conformance to the missing
protocol waits for its owning area. The oracle goldens for `compile_type_*`, `compile_*_init`,
`compile_sendable_*` and `compile_async_*` for the two message types, and for the two device
and performance query probes, record compilation success. These compile probes invoke no
process-state query or notification operation.

The operating system constants that `operatingSystem()` answers with
(https://developer.apple.com/documentation/foundation/1552984-anonymous) are outside this class.

## Documented behavior

### The shared agent

- `processInfo` makes the agent on its first use and answers that same object on every later
  use (processinfo/processinfo).

### Process information

- `arguments` holds everything of the process's `argv`, the executable's name first.
- `environment` maps the names of the variables of the environment the process was launched in
  to their values. The page does not say whether a later change of the environment shows.
- `globallyUniqueString` is made of the host name, the process identifier and a time stamp, so
  that it is unique on the network; each read makes a new string, and a counter keeps the
  strings of one process apart.
- In Apple's OSS implementation (swift-foundation, `ProcessInfo.swift`) the string is a UUID, the
  process identifier and 16 upper-case hexadecimal digits of a monotonic clock
  (`mach_absolute_time()` on Darwin), joined by hyphens. The identifier is interpolated as a
  plain decimal number, with no padding. It holds no host name. The fields G1–G6 observe on the
  simulator have this shape.
- `processIdentifier` is the process's identifier.
- `processName` is the process's name; it is used for the defaults and in error messages and
  does not identify the process. It can be set; the page warns that setting it is not thread
  safe and that other parts of the environment may depend on it.
- `isMacCatalystApp` is true for a Mac Catalyst app and for an iOS app on a Mac with Apple
  silicon, false otherwise; `isiOSAppOnMac` is true only for an iOS app that runs on a Mac and
  false on every platform other than macOS; `isiOSAppOnVision` is true only for an iOS app that
  runs on visionOS and false elsewhere. An app in the iOS simulator is none of these, so the
  pages lead to false for all three (P8).

### Host

- `hostName` is the name of the host the process runs on.
- `operatingSystemVersionString` is meant for people: localized, not for parsing.
- `operatingSystemVersion` is the version of the running system as an `OperatingSystemVersion`.
- `isOperatingSystemAtLeast(_:)` is true when the running system's version is the given one or
  later, comparing major, minor and patch.
- The structure is one type with two documented spellings: `OperatingSystemVersion` in Swift and
  `NSOperatingSystemVersion` in Objective-C (the Objective-C variant of
  foundation/operatingsystemversion).
- `OperatingSystemVersion()` has all three components zero; the memberwise initializer takes
  the three values. The components are the major, minor and update numbers (10, 9 and 3 of
  10.9.3).
- `operatingSystem()` answers a constant for the system (on macOS the Mach constant);
  `operatingSystemName()` its name. Both are deprecated since iOS 8.0.

### Machine

- `processorCount` is the number of processing cores the machine advertises (on macOS what
  `sysctl -n hw.ncpu` prints); `activeProcessorCount` is the number of cores actually active,
  which may be fewer (on macOS `hw.logicalcpu`).
- `physicalMemory` is the machine's physical memory in bytes.
- `systemUptime` is the time the system has been awake since it last restarted. Its page asks an
  app to declare a reason for its use in a privacy manifest; this changes nothing at run time
  that a probe could see.
- `isDeviceCertified(for:)` reports whether the device qualifies for the requested performance
  tier. `hasPerformanceProfile(_:)` reports whether the system is using the requested profile.
  A workload may cause throttling when the sustained profile is inactive.

### Thermal state and Low Power Mode

- `thermalState` is the system's current thermal state, one of `nominal`, `fair`, `serious` and
  `critical`, in that order of rising heat. `ThermalState` has `init?(rawValue: Int)`.
- `thermalStateDidChangeNotification` is posted when the state changes, with the agent as its
  object; an observer receives it only after it has read `thermalState` once.
- `isLowPowerModeEnabled` tells whether Low Power Mode is on; `NSProcessInfoPowerStateDidChange`
  is posted when it changes, with the agent as its object.
- `PowerStateDidChangeMessage` and `ThermalStateDidChangeMessage` are typed asynchronous messages
  with the process agent as subject. Each bridges its corresponding untyped notification in both
  directions. The power message prompts the observer to read `isLowPowerModeEnabled` for the
  current state; observing the thermal message requires reading `thermalState` first.
  Their message identifiers are members of `NotificationCenter.MessageIdentifier`.

### Activities

- `beginActivity(options:reason:)` starts an activity and answers a token object; the activity
  ends when that token is passed to `endActivity(_:)`. Options default to the empty set.
- `performActivity(options:reason:using:)` runs the block synchronously as an activity that ends
  when the block returns.
- `performExpiringActivity(withReason:using:)` queues the block on a concurrent queue and returns.
  In the background it tries to take a task assertion: if it gets one, the block runs with
  `false`; if it cannot, or the time runs out, the block runs with `true`. A block still running
  when the process is to be suspended is called a second time with `true`.
- `ActivityOptions` is an option set of `UInt64`. Its constants: `idleDisplaySleepDisabled`
  (the screen stays on), `idleSystemSleepDisabled` (no idle sleep),
  `suddenTerminationDisabled`, `automaticTerminationDisabled`, `userInitiated` (an action the user
  asked for), `userInitiatedAllowingIdleSystemSleep` (the same but idle sleep allowed: it
  includes the two termination flags and not `idleSystemSleepDisabled`), `userInteractive`,
  `background` (work not asked for by the user), `latencyCritical`, `trackingEnabled` and
  `animationTrackingEnabled` (signpost intervals around the activity). The pages give no raw
  values.

## Means of observation

A probe reads the members on the main thread of the test app and compares them with values that
the C library of the same process gives (`getpid()`, `CommandLine.arguments`, `getenv`,
`setenv`, `sysconf`), with each other, or with literals the probe states. Run-dependent
values such as the identifier, host name, uptime, environment values, paths, counts and
memory are checked through relations. A probe never starts a run loop longer than needed
for an asynchronous block (`performExpiringActivity`), and bounds that wait.

## Oracle results and implementation

- K1. Assigning the shared instance to an `NSObject` compiles
  (`compile_superclass_NSObject`).
- K2. Direct construction returns an object distinct from the shared agent
  (`compile_ProcessInfo_init`).
- K3. Whether `OperatingSystemVersion` itself conforms to Equatable, Hashable, Encodable and
  Decodable is recorded by a dynamic cast to each protocol existential
  (`compile_OperatingSystemVersion_equatable`, `_hashable`, `_codable`); all four casts report false.
- K4. Both version initializers compile (`compile_OperatingSystemVersion_init`).
  All three components can be reassigned and read back
  (`compile_OperatingSystemVersion_mutable`).

- K5. On iOS, `k5_user_name_resolution` selected the probe's fallback for `userName`
  and the class's `String` member for `processName`. The result establishes that the
  account-name member is unusable in this expression. The vendored declarations mark
  `userName` and `fullUserName` unavailable on iOS.

- K6. Dynamic casts to `CaseIterable` and `Comparable` report false for both types
  (`compile_ThermalState_case_iterable`, `compile_ThermalState_comparable`,
  `compile_ActivityOptions_case_iterable`, `compile_ActivityOptions_comparable`).
- K7. Both description protocol casts returned false in
  `compile_OperatingSystemVersion_customStringConvertible` and
  `compile_OperatingSystemVersion_customDebugStringConvertible`.

- P1, P3–P6. The shared object retains its identity across reads
  (`p1_shared_identity*`). Arguments equal the Swift command line (`p3_arguments_equal_commandline`).
  The initial name equals the last argument-zero path component (`p4_name_vs_arguments0`).
  Assignment preserves argument zero and accepts an empty name (`p5_set_name*`).
  The positive identifier equals getpid (`p6_pid_equals_getpid`, `p6_pid_positive`).
- P7–P8. Environment reads reflect setenv before and after a read, match getenv for PATH,
  and return nil for a missing key (`p7_env_*`). All three platform flags are false
  (`p8_catalyst_flags`).
- G1–G3. Reads are nonempty and distinct (`g1_*`). The oracle records seven fields.
  The first five are uppercase hexadecimal with widths 8, 4, 4, 4 and 12. The sixth
  matched the decimal process identifier without a leading zero in the recorded run
  (`g2_shape`, `g2_contains_pid`). The last is 16 uppercase hexadecimal digits.
  Two reads produced distinct strings with the same field count and PID
  (`g3_changing_field`). In `g4_field_repetition`, both reads had seven fields, both
  PID fields matched the process's unpadded decimal PID, and the whole strings differed.
  The hostname was absent (`g2_contains_host`), contrary to the documentation. The
  target uses a fresh UUID and the unpadded decimal PID.
- G5. `g5_suffix_counter_or_clock` checks the step between two back-to-back reads and
  across a driven 0.2 s wait against the `CLOCK_MONOTONIC_RAW` time measured around
  each read, at 24 MHz with margins of 2% and 240 ticks, so parsing and scheduling
  delays widen the accepted range with the step. The golden records that all three
  suffixes parsed, both steps increased and fell within their measured bounds, and
  the step across the wait exceeded 100,000 ticks. The check for a step under
  1,000 ticks across the wait returned false.
  The three rates measured by `g5_suffix_tick_rate`
  all classified within 2% of 24 MHz over driven intervals of 0.1, 0.2, and
  0.3 s. Apple's OSS reads `mach_absolute_time()`. Nashi converts raw monotonic
  uptime using the nominal 24 MHz rate supported by the pinned simulator's
  classification. The probe leaves the exact tick duration and rounding unmeasured.
- G6. The PID field matched the decimal process identifier, had no leading zero,
  and was at least as wide as the decimal identifier (`g6_pid_field_width`).
  The field had zero extra digits over the decimal PID. The short-PID check also
  returned true. It returns true for any PID of at least five digits, so this
  result leaves formatting for shorter PIDs unspecified.
  An observation that tells minimum-width-five padding from plain decimal needs a run whose PID
  is below 10000; a probe cannot choose its PID and recording the PID width would make the
  golden run-dependent, so no probe is added. The answer is taken from Apple's OSS
  implementation, which writes the identifier unpadded ("Process information"); no
  observation contradicts it.
- O1–O4. The pinned runtime reports 26.2.0 and Version 26.2 (Build 23C54)
  (`o1_os_version`, `o2_os_version_string`). Comparison is lexicographic, including
  negative and maximum inputs (`o3_at_least_*`). The default initializer zeroes the
  components. The memberwise initializer preserves its inputs and the description uses the
  `NSOperatingSystemVersion` spelling (`o4_version_*`). Required of Nashi: the structure's own
  name, which the standard library's default description prints, is `NSOperatingSystemVersion`,
  and `OperatingSystemVersion` names that same type (a type alias); `api-docs` lists both. The
  structure gains no description-protocol conformance, so both K7 casts stay false.
- O5. The pinned runtime returns the Mach constant 5 and the name `NSMACHOperatingSystem`
  (`o5_operating_system`, `o5_operating_system_name`). Both values survive renaming the
  process (`o5_operating_system_after_rename`). The target exposes the same Mach identity.
- O6. The hostname was nonempty, contained no whitespace or newlines, and matched a
  second read (`o6_hostname_stable`). The target retains the vendored hostname lookup.
- M1–M4. Counts match the corresponding sysconf values (`m1_counts_*`), memory is positive
  and page-aligned (`m2_memory`). It equals the sysconf physical page count multiplied by
  the sysconf page size (`m2_memory_sysconf`). Uptime is positive, nondecreasing, within 0.1 s of
  CLOCK_MONOTONIC_RAW, and advances between 0.1 and 1 s over a 0.1 s sleep (`m3_uptime_*`,
  `m4_uptime_after_sleep`). The target reads raw monotonic uptime. A virtual uptime clock
  would need to share the clock used by POSIX calls in the same process.
- T1–T3. The named thermal values are 0 through 3 and the simulator reports nominal. The
  failable initializer preserves all tested inputs, including -1, 4 and Int.max
  (`t1_thermal_init_raw`). All three public switch forms select the four named branches
  (`compile_enum_ThermalState_switch_exhaustive`,
  `compile_enum_ThermalState_switch_unknown_default`, and
  `compile_enum_ThermalState_switch_no_default`). Raw value 4 reached the
  `@unknown default` branch (`t1_thermal_unnamed_unknown_default`). The target imports an open
  integer enum and exposes it as `ProcessInfo.ThermalState`.
  Low Power Mode is false (`t2_low_power`). Both notification names are implemented
  from `t3_notification_names`. An observer filtering by the shared process agent receives
  one notification when the caller posts either name with that agent
  (`t3_power_notification_delivery`, `t3_thermal_notification_delivery`).
- A1–A2. All eleven masks and the empty set are implemented from `a1_option_raw_values`
  and `a1_empty_options`. The option containment relations are recorded in
  `a1_user_initiated_contains`. Each begin returns a distinct _NSActivityAssertion token
  and ending its activity returns (`a2_*`).
- A3 and A6. Ending an already ended token and ending a foreign object both return
  (`a3_end_twice`, `a3_end_foreign`). Starting a background activity and then a
  user-initiated activity, and ending both in the order they started, also returns
  (`a3_end_after_other_begin`). Beginning a background activity with an empty
  reason returns (`a6_begin_empty_reason`).
- A4–A5. Synchronous activity calls the block once on the calling thread for empty
  options, and once with userInitiated (`a4_perform_*`). A nested activity's callback runs
  between the start and end of the outer callback, and the outer call returns afterward
  (`a4_perform_nested`). The foreground expiring
  activity recorded one `false` argument (`a5_expiring_sequence`) and ran off the main
  thread (`a5_expiring_thread`). In the gate probe, the callback finished and observed
  the gate opened after the call returned (`a5_expiring_not_synchronous`). The target
  submits this work asynchronously to a concurrent queue, where callback entry can
  race with the caller's return. In `a5_expiring_entry_gate`, the caller observed entry
  within the wait, the callback observed the gate open and finished, and the recorded
  entry count was one. In `a5_expiring_entry_order`, the callback entered within the
  wait and the return marker preceded the entry marker in the recorded run. The caller
  writes its marker after the method returns. The worker and caller can acquire the
  recorder lock in either order, even if the callback starts after the return.

## Ended the process

- `performActivity(options:reason:using:)` on `ProcessInfo.processInfo` with an empty reason string
  (observed on the oracle: an `NSInvalidArgumentException`, "Cannot begin activity without reason
  string or empty reason string", ends the process). Precondition: the reason must be non-empty.
  Public probes one step short: `a4_perform_sync` and `a4_perform_user_initiated` call it with
  non-empty reasons and other options.

## Not probed

- The compile probes establish the member types and Sendable conformances.
- The deprecation warning of `operatingSystem()` and `operatingSystemName()`: a warning changes
  neither whether source builds nor what it does, and a golden holds no compiler diagnostic. The
  deprecation is taken from the pages and recorded in `api-docs`.
- Whether Swift source on iOS can name the structure `NSOperatingSystemVersion`: the Swift
  declaration of its page is `OperatingSystemVersion` only, and a probe that writes the other name
  and does not build records nothing. An official compiler diagnostic for that name would settle it.
- The hostname source requires observing a host whose network name, configured local name
  and gethostname value differ.
- Whether a particular UUID field can repeat on successive reads is unsettled. The target
  generates independent UUIDs, which can share a field. Whole-string uniqueness can be
  checked without requiring every UUID field to change.
- Whether callback entry can precede the caller's return remains open. The entry-order
  probe appends its return marker after the call returns and acquires the event lock.
  An entry marker recorded first could mean that the callback entered before return or
  during the gap between return and appending the marker.
- The description of the agent and of an activity token (they hold an address).
- The values of the identifier, host name, uptime, counts, memory and environment: they differ
  between runs or hosts; only the relations above are probed.
- Automatic posting of the two notifications: the simulator's thermal state and Low Power Mode cannot be
  changed by a probe through public API. Settled only by an input that changes them, which no
  probe has.
- `performExpiringActivity` in the background and the second call on suspension: a probe app runs
  in the foreground.
- `processName` set from two threads at once: the page says it is not thread safe, so no answer
  is stable.

- The minimum suffix step when two calls read the same clock tick. An observation
  would need two reads within one tick. The target uses the clock reading directly
  as in Apple's OSS, with a fresh UUID for each call.

## Probes

Public: `conformance/probes/Foundation/ProcessInfo/`. The `compile_*` probes (members as key paths
or function types, the types, `Sendable`, the two notification names) record `compiled` or the
conformance. K1–K4 have successful compile goldens. K5 is probed by
`k5_user_name_resolution`.
The runtime probes are named by memo item (`p1` to `p8`, `g1` to `g6`, `o1` to `o6`,
`m1` to `m4`, `t1` to `t3`, `a1` to `a6`). `A3` (`endActivity` twice or of
a foreign object) is probed by `a3_*` and the empty reason of `beginActivity` by `a6_*`. K2 (`compile_ProcessInfo_init`), K3
(`compile_OperatingSystemVersion_equatable|hashable|codable`) and the `ThermalState` switch forms
(`compile_enum_ThermalState_switch_*`) are public probes.
O5 is probed by `o5_*` and `compile_operatingSystem`, `compile_operatingSystemName`; K6 by
dynamic casts in `compile_ThermalState_case_iterable`, `_comparable` and
`compile_ActivityOptions_case_iterable`, `_comparable`.

The public `o4_version_description` and `o4_version_description_reported` goldens
record the default description of a memberwise-initialized value and of
`ProcessInfo.processInfo.operatingSystemVersion`, respectively. Both use the
`NSOperatingSystemVersion` type name. The target declares the structure with
that name and exposes the Swift spelling as a type alias.

Holdout: `conformance/holdout/Foundation/ProcessInfo/` holds probes of the shared agent, the
identifier, the environment, `globallyUniqueString`, the version boundaries, the counts, the thermal
raw values, the activity options and the deprecated operating system queries,
each with other inputs than the public ones.
