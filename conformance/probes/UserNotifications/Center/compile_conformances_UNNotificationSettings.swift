// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNNotificationSettings(_ r: Recorder) {
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotificationSettings.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotificationSettings.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotificationSettings.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationSettings.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationSettings.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotificationSettings.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotificationSettings.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotificationSettings.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotificationSettings.self)
    r.record("compiles", true)
}
