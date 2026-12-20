// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNNotificationSetting(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNNotificationSetting.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationSetting.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNNotificationSetting.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNNotificationSetting.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNNotificationSetting.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNNotificationSetting.self)
    r.record("compiles", true)
}
