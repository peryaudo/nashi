// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNMutableNotificationContent(_ r: Recorder) {
    let _: () -> UNMutableNotificationContent = { UNMutableNotificationContent() }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.title = input
        return value.title
    }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.subtitle = input
        return value.subtitle
    }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.body = input
        return value.body
    }
    let _: (UNMutableNotificationContent, NSNumber?) -> NSNumber? = { value, input in
        value.badge = input
        return value.badge
    }
    let _: (UNMutableNotificationContent, UNNotificationSound?) -> UNNotificationSound? = { value, input in
        value.sound = input
        return value.sound
    }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.categoryIdentifier = input
        return value.categoryIdentifier
    }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.threadIdentifier = input
        return value.threadIdentifier
    }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.launchImageName = input
        return value.launchImageName
    }
    let _: (UNMutableNotificationContent, String?) -> String? = { value, input in
        value.targetContentIdentifier = input
        return value.targetContentIdentifier
    }
    let _: (UNMutableNotificationContent, Double) -> Double = { value, input in
        value.relevanceScore = input
        return value.relevanceScore
    }
    let _: (UNMutableNotificationContent, String?) -> String? = { value, input in
        value.filterCriteria = input
        return value.filterCriteria
    }
    let _: (UNMutableNotificationContent, String) -> String = { value, input in
        value.summaryArgument = input
        return value.summaryArgument
    }
    let _: (UNMutableNotificationContent, Int) -> Int = { value, input in
        value.summaryArgumentCount = input
        return value.summaryArgumentCount
    }
    let _: (UNMutableNotificationContent, [AnyHashable: Any]) -> [AnyHashable: Any] = { value, input in
        value.userInfo = input
        return value.userInfo
    }
    let _: (NSCoder) -> UNMutableNotificationContent? = { UNMutableNotificationContent(coder: $0) }
    let _: (UNMutableNotificationContent, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNMutableNotificationContent.supportsSecureCoding }
    let _: (UNMutableNotificationContent) -> Any = { value in value.copy(with: nil) }
    let _: (UNMutableNotificationContent) -> Any = { value in value.mutableCopy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNMutableNotificationContent.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNMutableNotificationContent.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNMutableNotificationContent.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNMutableNotificationContent.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNMutableNotificationContent.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNMutableNotificationContent.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNMutableNotificationContent.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNMutableNotificationContent.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNMutableNotificationContent.self)
    func requireNSMutableCopying<T: NSMutableCopying>(_: T.Type) {}
    requireNSMutableCopying(UNMutableNotificationContent.self)
    r.record("compiles", true)
}
