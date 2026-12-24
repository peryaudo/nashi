// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNCalendarNotificationTrigger(_ r: Recorder) {
    let _: (DateComponents, Bool) -> UNCalendarNotificationTrigger = {
        UNCalendarNotificationTrigger(dateMatching: $0, repeats: $1)
    }
    let _: (UNCalendarNotificationTrigger) -> DateComponents = { value in value.dateComponents }
    let _: (UNCalendarNotificationTrigger) -> Date? = { value in value.nextTriggerDate() }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNCalendarNotificationTrigger.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNCalendarNotificationTrigger.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNCalendarNotificationTrigger.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNCalendarNotificationTrigger.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNCalendarNotificationTrigger.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNCalendarNotificationTrigger.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNCalendarNotificationTrigger.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNCalendarNotificationTrigger.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNCalendarNotificationTrigger.self)
    r.record("compiles", true)
}
