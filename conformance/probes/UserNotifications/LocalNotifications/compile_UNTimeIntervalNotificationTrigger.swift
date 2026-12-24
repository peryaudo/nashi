// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNTimeIntervalNotificationTrigger(_ r: Recorder) {
    let _: (TimeInterval, Bool) -> UNTimeIntervalNotificationTrigger = {
        UNTimeIntervalNotificationTrigger(timeInterval: $0, repeats: $1)
    }
    let _: (UNTimeIntervalNotificationTrigger) -> TimeInterval = { value in value.timeInterval }
    let _: (UNTimeIntervalNotificationTrigger) -> Date? = { value in value.nextTriggerDate() }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNTimeIntervalNotificationTrigger.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNTimeIntervalNotificationTrigger.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNTimeIntervalNotificationTrigger.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNTimeIntervalNotificationTrigger.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNTimeIntervalNotificationTrigger.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNTimeIntervalNotificationTrigger.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNTimeIntervalNotificationTrigger.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNTimeIntervalNotificationTrigger.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNTimeIntervalNotificationTrigger.self)
    r.record("compiles", true)
}
