// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNUserNotificationCenter(_ r: Recorder) {
    func requireCVarArg<T: CVarArg>(_: T.Type) {}
    requireCVarArg(UNUserNotificationCenter:CVarArg.self)
    func requireCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T.Type) {}
    requireCustomDebugStringConvertible(UNUserNotificationCenter:CVarArg.self)
    func requireCustomStringConvertible<T: CustomStringConvertible>(_: T.Type) {}
    requireCustomStringConvertible(UNUserNotificationCenter:CVarArg.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNUserNotificationCenter:CVarArg.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNUserNotificationCenter:CVarArg.self)
    func requireNSObjectProtocol<T: NSObjectProtocol>(_: T.Type) {}
    requireNSObjectProtocol(UNUserNotificationCenter:CVarArg.self)
    r.record("compiles", true)
}
