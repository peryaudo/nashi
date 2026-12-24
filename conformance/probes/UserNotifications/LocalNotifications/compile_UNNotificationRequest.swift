// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_LocalNotifications_compile_UNNotificationRequest(_ r: Recorder) {
    let _: (String, UNNotificationContent, UNNotificationTrigger?) -> UNNotificationRequest = {
        UNNotificationRequest(identifier: $0, content: $1, trigger: $2)
    }
    let _: (UNNotificationRequest) -> String = { value in value.identifier }
    let _: (UNNotificationRequest) -> UNNotificationTrigger? = { value in value.trigger }
    let _: (NSCoder) -> UNNotificationRequest? = { UNNotificationRequest(coder: $0) }
    let _: (UNNotificationRequest, NSCoder) -> Void = { value, coder in value.encode(with: coder) }
    let _: () -> Bool = { UNNotificationRequest.supportsSecureCoding }
    let _: (UNNotificationRequest) -> Any = { value in value.copy(with: nil) }
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNNotificationRequest.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNNotificationRequest.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNNotificationRequest.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationRequest.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationRequest.self)
    func requireNSCoding<T: NSCoding>(_: T.Type) {}
    requireNSCoding(UNNotificationRequest.self)
    func requireNSCopying<T: NSCopying>(_: T.Type) {}
    requireNSCopying(UNNotificationRequest.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNNotificationRequest.self)
    func requireNSSecureCoding<T: NSSecureCoding>(_: T.Type) {}
    requireNSSecureCoding(UNNotificationRequest.self)
    r.record("compiles", true)
}
