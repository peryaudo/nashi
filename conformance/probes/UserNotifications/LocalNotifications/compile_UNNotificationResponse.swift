// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationResponse(_ r: Recorder) {
    let _: (UNNotificationResponse) -> String = { value in value.actionIdentifier }
    let _: (NSCoder) -> UNNotificationResponse? = { UNNotificationResponse(coder: $0) }
    let _: (UNNotificationResponse, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNNotificationResponse.supportsSecureCoding }
    let _: (UNNotificationResponse) -> Any = { value in value.copy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotificationResponse.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotificationResponse.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotificationResponse.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationResponse.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationResponse.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotificationResponse.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotificationResponse.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotificationResponse.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotificationResponse.self)
    r.record("compiles", true)
}
