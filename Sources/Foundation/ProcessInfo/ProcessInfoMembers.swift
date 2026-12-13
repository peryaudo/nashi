// SPDX-License-Identifier: Apache-2.0
// The members of the area Foundation/ProcessInfo that the exported `ProcessInfo` of swift-foundation
// does not declare outside Apple's framework build (docs/spec/Foundation/ProcessInfo.md, "What Nashi
// declares"). Declared from https://developer.apple.com/documentation/foundation/processinfo and
// the pages of these members.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension ProcessInfo {
    public var isMacCatalystApp: Bool {
        nashiUnimplemented("ProcessInfo.isMacCatalystApp")
    }

    public var isiOSAppOnMac: Bool {
        nashiUnimplemented("ProcessInfo.isiOSAppOnMac")
    }

    @available(iOS 26.1, *)
    public var isiOSAppOnVision: Bool {
        nashiUnimplemented("ProcessInfo.isiOSAppOnVision")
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
        nashiUnimplemented("ProcessInfo.thermalState")
    }

    public var isLowPowerModeEnabled: Bool {
        nashiUnimplemented("ProcessInfo.isLowPowerModeEnabled")
    }

    public static var thermalStateDidChangeNotification: NSNotification.Name {
        nashiUnimplemented("ProcessInfo.thermalStateDidChangeNotification")
    }

    public func beginActivity(options: ProcessInfo.ActivityOptions = [], reason: String) -> any NSObjectProtocol {
        nashiUnimplemented("ProcessInfo.beginActivity(options:reason:)")
    }

    public func endActivity(_ activity: any NSObjectProtocol) {
        nashiUnimplemented("ProcessInfo.endActivity(_:)")
    }

    public func performActivity(options: ProcessInfo.ActivityOptions = [], reason: String, using block: @escaping () -> Void) {
        nashiUnimplemented("ProcessInfo.performActivity(options:reason:using:)")
    }

    public func performExpiringActivity(withReason reason: String, using block: @escaping @Sendable (Bool) -> Void) {
        nashiUnimplemented("ProcessInfo.performExpiringActivity(withReason:using:)")
    }
}

extension ProcessInfo {
    public struct ActivityOptions: OptionSet, Sendable, BitwiseCopyable {
        public var rawValue: UInt64 {
            nashiUnimplemented("ProcessInfo.ActivityOptions.rawValue")
        }

        public init(rawValue: UInt64) {
            nashiUnimplemented("ProcessInfo.ActivityOptions.init(rawValue:)")
        }

        public static var idleDisplaySleepDisabled: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.idleDisplaySleepDisabled")
        }

        public static var idleSystemSleepDisabled: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.idleSystemSleepDisabled")
        }

        public static var suddenTerminationDisabled: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.suddenTerminationDisabled")
        }

        public static var automaticTerminationDisabled: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.automaticTerminationDisabled")
        }

        public static var userInitiated: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.userInitiated")
        }

        public static var userInteractive: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.userInteractive")
        }

        public static var userInitiatedAllowingIdleSystemSleep: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.userInitiatedAllowingIdleSystemSleep")
        }

        public static var background: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.background")
        }

        public static var latencyCritical: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.latencyCritical")
        }

        public static var animationTrackingEnabled: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.animationTrackingEnabled")
        }

        public static var trackingEnabled: ProcessInfo.ActivityOptions {
            nashiUnimplemented("ProcessInfo.ActivityOptions.trackingEnabled")
        }
    }

    public enum ThermalState: RawRepresentable, Sendable, BitwiseCopyable {
        case nominal
        case fair
        case serious
        case critical

        public init?(rawValue: Int) {
            nashiUnimplemented("ProcessInfo.ThermalState.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("ProcessInfo.ThermalState.rawValue")
        }
    }
}

extension NSNotification.Name {
    public static var NSProcessInfoPowerStateDidChange: NSNotification.Name {
        nashiUnimplemented("NSNotification.Name.NSProcessInfoPowerStateDidChange")
    }
}
