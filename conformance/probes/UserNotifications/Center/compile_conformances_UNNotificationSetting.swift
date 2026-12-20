// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNNotificationSetting(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNNotificationSetting:BitwiseCopyable.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationSetting:BitwiseCopyable.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationSetting:BitwiseCopyable.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNNotificationSetting:BitwiseCopyable.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNNotificationSetting:BitwiseCopyable.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNNotificationSetting:BitwiseCopyable.self)
    r.record("compiles", true)
}
