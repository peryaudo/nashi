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
apart. No golden of the area exists yet, so nothing here is an oracle answer: everything not
documented stays under "Unspecified" or "Not probed" until the oracle run.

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

(`...` stands for `https://developer.apple.com/documentation/foundation`.) The pinned target is
iOS 26.2; availability below is what the pages state.

## Scope

### The declarations

`api-docs/Foundation.json` holds 87 entries of the area: the class with the eight conformances
the page lists (it inherits from `NSObject`, and conforms to `CVarArg`,
`CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
`NSObjectProtocol`, `Sendable`, `SendableMetatype`), its members, `OperatingSystemVersion`, the
nested `ActivityOptions` and `ThermalState`, and `NSNotification.Name.NSProcessInfoPowerStateDidChange`.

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

### What Nashi declares

The module `Foundation` of the target exports swift-foundation's `ProcessInfo` and
`OperatingSystemVersion` (`ThirdParty/swift-foundation/README.md`). Outside Apple's framework
build that `ProcessInfo` declares `processInfo`, `arguments`, `environment`,
`globallyUniqueString`, `processIdentifier`, `processName` (get and set), `userName`,
`fullUserName`, `hostName`, `operatingSystemVersionString`, `operatingSystemVersion`,
`isOperatingSystemAtLeast(_:)`, `processorCount`, `activeProcessorCount`, `physicalMemory` and
`systemUptime`, and `OperatingSystemVersion` with its two initializers and three components.

Every other member of the area that iOS has is declared in
`Sources/Foundation/ProcessInfo/ProcessInfoMembers.swift` with the body
`nashiUnimplemented("<name>")`, `<name>` the entry's name: `isMacCatalystApp`, `isiOSAppOnMac`,
`isiOSAppOnVision`, `operatingSystem()`, `operatingSystemName()`, `thermalState`,
`isLowPowerModeEnabled`, `thermalStateDidChangeNotification`, the four activity methods, the
structure `ActivityOptions` (its raw value, its initializer, its eleven constants), the
enumeration `ThermalState` (four cases; `init(rawValue:)` and `rawValue` trap, since no page gives
the raw values) and `NSNotification.Name.NSProcessInfoPowerStateDidChange`.

### Where the vendored type differs from the pages

For the implementer (ADR-0099: the vendored type is corrected where the goldens differ); each
point is also an item under "Unspecified" or decided by the compiler's answer to a compile probe:

- V1. The page makes `ProcessInfo` a subclass of `NSObject` with the conformances above; the
  vendored class is a `final class` of its own that conforms to `Sendable` only.
- V2. The page lists only `BitwiseCopyable`, `Sendable` and `SendableMetatype` for
  `OperatingSystemVersion`; the vendored structure also declares `Hashable` and `Codable` (K3).
- V3. The pages declare the three components with `var`; the vendored ones are `let` (K4).
- V4. `userName` and `fullUserName` are macOS only; the vendored class exposes them on the target
  (K5).
- V5. `processInfo` is a `class var` on the page and a `static let` in the vendored class; to a
  caller both read the same.

### Not in this area

On the class's page but left to later areas, because their types belong elsewhere:
`isDeviceCertified(for:)` and `hasPerformanceProfile(_:)` (iOS 18.0; they name
`NSDeviceCertification` and `NSProcessPerformanceProfile`), `ProcessInfo.PowerStateDidChangeMessage`
and `ProcessInfo.ThermalStateDidChangeMessage` (iOS 26.0, the typed messages of
`NotificationCenter`), and the operating system constants that `operatingSystem()` answers with
(https://developer.apple.com/documentation/foundation/1552984-anonymous). They are not in
`api-docs` and not declared.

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
- `OperatingSystemVersion()` has all three components zero; the memberwise initializer takes
  the three values. The components are the major, minor and update numbers (10, 9 and 3 of
  10.9.3).
- `operatingSystem()` answers a constant for the system (on macOS the Mach constant);
  `operatingSystemName()` its name. Both are deprecated.

### Machine

- `processorCount` is the number of processing cores the machine advertises (on macOS what
  `sysctl -n hw.ncpu` prints); `activeProcessorCount` is the number of cores actually active,
  which may be fewer (on macOS `hw.logicalcpu`).
- `physicalMemory` is the machine's physical memory in bytes.
- `systemUptime` is the time the system has been awake since it last restarted. Its page asks an
  app to declare a reason for its use in a privacy manifest; this changes nothing at run time
  that a probe could see.

### Thermal state and Low Power Mode

- `thermalState` is the system's current thermal state, one of `nominal`, `fair`, `serious` and
  `critical`, in that order of rising heat. `ThermalState` has `init?(rawValue: Int)`.
- `thermalStateDidChangeNotification` is posted when the state changes, with the agent as its
  object; an observer receives it only after it has read `thermalState` once.
- `isLowPowerModeEnabled` tells whether Low Power Mode is on; `NSProcessInfoPowerStateDidChange`
  is posted when it changes, with the agent as its object.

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
`setenv`, `sysconf`), with each other, or with literals the probe states. It never prints a
value that differs between runs: the identifier, host name, uptime, environment values, paths,
counts and memory are printed only as the truth of a relation. A probe never starts a run loop
longer than needed for an asynchronous block (`performExpiringActivity`), and bounds that wait.

## Unspecified: confirm with a probe

### K: what the compiler decides (compile probes)

- K1. Whether `ProcessInfo` is a subclass of `NSObject` on the simulator: a probe that assigns
  `ProcessInfo.processInfo` to a constant of type `NSObject` compiles or is refused (the page says
  it is; V1).
- K2. Whether `ProcessInfo()` compiles: the page lists no initializer, `NSObject` has `init()`.
  Answers: compiles (and then whether the object is `processInfo`, P2), or refused.
- K3. Whether `OperatingSystemVersion` is `Equatable`, `Hashable`, `Codable` on the simulator:
  three probes, each using one (`==`, a `Set`, `JSONEncoder`), compile or are refused (V2).
- K4. Whether a component of a `var OperatingSystemVersion` can be assigned
  (`v.majorVersion = 1`): compiles or refused (V3).
- K5. Whether `ProcessInfo.processInfo.userName` compiles for iOS: refused as unavailable is what
  the pages lead to (V4).
- K6. Whether `ThermalState` and `ActivityOptions` are `CaseIterable` / `Comparable`: the pages do
  not list them; a probe using `ThermalState.allCases` and one using `<` compile or are refused.
- K7. Whether `operatingSystem()` warns as deprecated (the diagnostic text is the answer).

### P: the process

- P1. `processInfo === processInfo` (documented true) and, after K1, whether
  `ProcessInfo.processInfo.isEqual(ProcessInfo.processInfo)`.
- P2. If K2 compiles: whether `ProcessInfo() === ProcessInfo.processInfo`.
- P3. Whether `arguments == CommandLine.arguments`, and whether `arguments.count` is 1 for an app
  launched without arguments (answers: true/false; the count).
- P4. Whether `processName` equals the last path component of `arguments[0]`, and whether it
  equals the bundle's executable name.
- P5. After `processName = "x"`: what `processName` reads (`"x"`, the old name), whether
  `arguments[0]` changed, and after `processName = ""` what it reads.
- P6. Whether `processIdentifier == getpid()`.
- P7. `environment`: whether a variable set by `setenv` after the first read of `environment`
  shows in a second read (answers: shows / does not: a snapshot), whether one set before the
  first read shows, and whether `environment["PATH"] == String(cString: getenv("PATH"))`.
- P8. `isMacCatalystApp`, `isiOSAppOnMac`, `isiOSAppOnVision` in the simulator (false expected,
  each of the three printed).

### G: `globallyUniqueString`

- G1. Whether two successive reads differ (documented: they do).
- G2. Its shape, printed as a pattern and not as the string: the number of hyphen-separated
  fields, the length of each, and whether each is upper-case hexadecimal; whether the string
  holds the process identifier in decimal or in hexadecimal, and whether it holds the host name.
- G3. Whether a field changes between two successive reads and which one (the counter), and by
  how much in hexadecimal value.

### O: the operating system

- O1. `operatingSystemVersion` of the pinned runtime: the three components (fixed by the runtime,
  so stable between runs on the oracle).
- O2. `operatingSystemVersionString` of the pinned runtime: whether it has the form
  `Version <major>.<minor>[.<patch>] (Build <build>)`, whether the patch is left out when it is
  zero, and the whole string (fixed by the runtime).
- O3. `isOperatingSystemAtLeast(_:)` at the boundaries: the running version itself (true by the
  page), the running version with patch + 1, with minor + 1 and patch 0, with major + 1 and the
  rest 0, with major − 1 and minor 99, all zero, and components that are negative (−1, −1, −1)
  or `Int.max` (answers: true/false each).
- O4. `OperatingSystemVersion()` components (documented 0, 0, 0) and
  `String(describing:)` of `OperatingSystemVersion(majorVersion: 1, minorVersion: 2, patchVersion: 3)`
  (the text is the answer).
- O5. `operatingSystem()` and `operatingSystemName()` in the simulator (the integer and the
  string are the answers).
- O6. `hostName`: whether it is non-empty, and whether it equals what `gethostname` gives
  (printed only as the truth of the comparison).

### M: the machine

- M1. Whether `processorCount >= activeProcessorCount`, whether `activeProcessorCount >= 1`, and
  whether `processorCount` equals `sysconf(_SC_NPROCESSORS_CONF)` and `activeProcessorCount`
  equals `sysconf(_SC_NPROCESSORS_ONLN)` (each answered true or false).
- M2. Whether `physicalMemory > 0` and whether it is a multiple of `sysconf(_SC_PAGESIZE)`, and
  whether it equals pages × page size from `sysconf`.
- M3. `systemUptime`: whether two successive reads are non-decreasing, whether it is greater than
  zero, and whether it differs from `clock_gettime(CLOCK_UPTIME_RAW)` (no sleep counted) or
  `CLOCK_MONOTONIC_RAW` by less than 0.1 s; which of the two clocks it follows decides the
  implementation (answers: either, both, neither).
- M4. Whether two reads separated by `usleep(100_000)` differ by at least 0.1 s and at most 1 s.

### T: thermal state and power

- T1. `thermalState` in the simulator (one case expected stable: `nominal`) and the raw value of
  each of the four cases (`rawValue`), and `ThermalState(rawValue:)` for −1, 0 to 3, 4 and
  `Int.max` (nil or the case). The four raw values are a domain no rule generates: record all four.
- T2. `isLowPowerModeEnabled` in the simulator (false expected).
- T3. The `rawValue` of `thermalStateDidChangeNotification` and of
  `NSNotification.Name.NSProcessInfoPowerStateDidChange` (two strings; recorded whole).

### A: activities

- A1. The raw value of each of the eleven `ActivityOptions` constants, and whether
  `userInitiated` contains `idleSystemSleepDisabled`, `suddenTerminationDisabled`,
  `automaticTerminationDisabled`; whether `userInitiatedAllowingIdleSystemSleep` equals
  `userInitiated` minus `idleSystemSleepDisabled`. The eleven raw values are a domain no rule
  generates: record all eleven.
- A2. The token of `beginActivity`: whether it is an `NSObject`, whether two tokens of two calls
  are the same object, and `String(describing: type(of: token))` (a class name; stable).
- A3. `endActivity` of a token twice, and of an object that no `beginActivity` answered
  (`NSObject()`): whether the call returns normally or the process ends. A probe that may end the
  process is a probe of its own.
- A4. `performActivity`: whether the block has run when the call returns (documented: it is
  synchronous), whether it ran on the calling thread, whether it ran exactly once; the same with
  options `[]` and `.userInitiated`.
- A5. `performExpiringActivity` from a foreground app: whether the block has run when the call
  returns (documented: no, asynchronously), whether it is called once with `false`, whether it
  runs on the main thread, and the sequence of its arguments within a bounded wait of 2 s
  (answers: `[false]`, `[true]`, `[false, true]`, or no call).

## Ended the process

- `performActivity(options:reason:using:)` on `ProcessInfo.processInfo` with an empty reason string
  (observed on the oracle: an `NSInvalidArgumentException`, "Cannot begin activity without reason
  string or empty reason string", ends the process). Precondition: the reason must be non-empty.
  Public probes one step short: `a4_perform_sync` and `a4_perform_user_initiated` call it with
  non-empty reasons and other options.

## Not probed

- The description of the agent and of an activity token (they hold an address).
- The values of the identifier, host name, uptime, counts, memory and environment: they differ
  between runs or hosts; only the relations above are probed.
- The two notifications being posted: the simulator's thermal state and Low Power Mode cannot be
  changed by a probe through public API. Settled only by an input that changes them, which no
  probe has.
- `performExpiringActivity` in the background and the second call on suspension: a probe app runs
  in the foreground.
- `processName` set from two threads at once: the page says it is not thread safe, so no answer
  is stable.

## Probes

Public: `conformance/probes/Foundation/ProcessInfo/`. The `compile_*` probes (members as key paths
or function types, the types, `Sendable`, the two notification names) record `compiled` or the
conformance. The refusable items K1 to K7 have no probe yet: a probe the compiler refuses has no
golden, so they wait for a way to record a diagnostic. The others are named by their memo item
(`p1` to `p8`, `g1` to `g3`, `o1` to `o6`, `m1` to `m4`, `t1` to `t3`, `a1` to `a5`); each records
one behavior and, for run-dependent facts, only a relation. `A3` (`endActivity` twice or of a
foreign object) is not probed because it may end the process.

Holdout: `conformance/holdout/Foundation/ProcessInfo/` holds probes of the shared agent, the
identifier, the environment, `globallyUniqueString`, the version boundaries, the counts, the thermal
raw values and the activity options, each with other inputs than the public ones.
