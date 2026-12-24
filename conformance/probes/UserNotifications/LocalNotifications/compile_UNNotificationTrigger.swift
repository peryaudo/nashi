// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationTrigger(_ r: Recorder) {
    let _: (UNNotificationTrigger) -> Bool = { value in value.repeats }
    let _: (NSCoder) -> UNNotificationTrigger? = { UNNotificationTrigger(coder: $0) }
    let _: (UNNotificationTrigger, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNNotificationTrigger.supportsSecureCoding }
    let _: (UNNotificationTrigger) -> Any = { value in value.copy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotificationTrigger.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotificationTrigger.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotificationTrigger.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationTrigger.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationTrigger.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotificationTrigger.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotificationTrigger.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotificationTrigger.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotificationTrigger.self)
    r.record("compiles", true)
}
