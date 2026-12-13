// SPDX-License-Identifier: Apache-2.0
// The members of the area Foundation/ProcessInfo that the exported `ProcessInfo` of swift-foundation
// does not declare outside Apple's framework build (docs/spec/Foundation/ProcessInfo.md, "What Nashi
// declares"). Declared from https://developer.apple.com/documentation/foundation/processinfo and
// the pages of these members.

import Dispatch
import ObjectiveC
internal import Synchronization
import FoundationEssentials
internal import NashiRuntime

extension ProcessInfo {
    public var isMacCatalystApp: Bool {
        false
    }

    public var isiOSAppOnMac: Bool {
        false
    }

    @available(iOS 26.1, *)
    public var isiOSAppOnVision: Bool {
        false
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0)
    public func operatingSystem() -> Int {
        nashiUnimplemented("ProcessInfo.operatingSystem()")
    }

    @available(iOS, introduced: 2.0, deprecated: 8.0)
    public func operatingSystemName() -> String {
        nashiUnimplemented("ProcessInfo.operatingSystemName()")
    }

    public var thermalState: ProcessInfo.ThermalState {
        .nominal
    }

    public var isLowPowerModeEnabled: Bool {
        false
    }

    public static var thermalStateDidChangeNotification: NSNotification.Name {
        NSNotification.Name(rawValue: "NSProcessInfoThermalStateDidChangeNotification")
    }

    public func beginActivity(options: ProcessInfo.ActivityOptions = [], reason: String) -> any NSObjectProtocol {
        _NSActivityAssertion(options: options)
    }

    public func endActivity(_ activity: any NSObjectProtocol) {
        (activity as? _NSActivityAssertion)?.end()
    }

    public func performActivity(options: ProcessInfo.ActivityOptions = [], reason: String, using block: @escaping () -> Void) {
        precondition(!reason.isEmpty, "Activity reason must be non-empty")
        let activity = beginActivity(options: options, reason: reason)
        defer { endActivity(activity) }
        block()
    }

    public func performExpiringActivity(withReason reason: String, using block: @escaping @Sendable (Bool) -> Void) {
        DispatchQueue.global().async {
            let activity = self.beginActivity(reason: reason)
            defer { self.endActivity(activity) }
            block(false)
        }
    }
}

extension ProcessInfo {
    @frozen
    public struct ActivityOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt64

        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }

        // Oracle records all eleven masks (memo A1).
        public static let idleDisplaySleepDisabled = ActivityOptions(rawValue: 0x10000000000)
        public static let idleSystemSleepDisabled = ActivityOptions(rawValue: 0x100000)
        public static let suddenTerminationDisabled = ActivityOptions(rawValue: 0x4000)
        public static let automaticTerminationDisabled = ActivityOptions(rawValue: 0x8000)
        public static let userInitiated = ActivityOptions(rawValue: 0xFFFFFF)
        public static let userInitiatedAllowingIdleSystemSleep = ActivityOptions(rawValue: 0xEFFFFF)
        public static let userInteractive = ActivityOptions(rawValue: 0xFF00FFFFFF)
        public static let background = ActivityOptions(rawValue: 0xFF)
        public static let latencyCritical = ActivityOptions(rawValue: 0xFF00000000)
        public static let trackingEnabled = ActivityOptions(rawValue: 0x400000000000)
        public static let animationTrackingEnabled = ActivityOptions(rawValue: 0x200000000000)
    }

    // Preserve unnamed integer values observed on the simulator (memo T1).
    public struct ThermalState: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int

        public init?(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let nominal = ThermalState(rawValue: 0)!
        public static let fair = ThermalState(rawValue: 1)!
        public static let serious = ThermalState(rawValue: 2)!
        public static let critical = ThermalState(rawValue: 3)!
    }
}

private final class _NSActivityAssertion: NSObject {
    private let options: Mutex<ProcessInfo.ActivityOptions?>

    init(options: ProcessInfo.ActivityOptions) {
        self.options = Mutex(options)
        super.init()
    }

    func end() {
        options.withLock { $0 = nil }
    }
}

extension NSNotification.Name {
    public static var NSProcessInfoPowerStateDidChange: NSNotification.Name {
        NSNotification.Name(rawValue: "NSProcessInfoPowerStateDidChangeNotification")
    }
}
