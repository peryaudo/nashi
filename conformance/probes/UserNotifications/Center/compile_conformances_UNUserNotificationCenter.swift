// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNUserNotificationCenter(_ r: Recorder) {
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNUserNotificationCenter.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNUserNotificationCenter.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNUserNotificationCenter.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNUserNotificationCenter.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNUserNotificationCenter.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNUserNotificationCenter.self)
    r.record("compiles", true)
}
