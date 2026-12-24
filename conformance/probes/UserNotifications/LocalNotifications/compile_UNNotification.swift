// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotification(_ r: Recorder) {
    let _: (UNNotification) -> Date = { value in value.date }
    let _: (NSCoder) -> UNNotification? = { UNNotification(coder: $0) }
    let _: (UNNotification, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNNotification.supportsSecureCoding }
    let _: (UNNotification) -> Any = { value in value.copy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotification.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotification.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotification.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotification.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotification.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotification.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotification.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotification.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotification.self)
    r.record("compiles", true)
}
