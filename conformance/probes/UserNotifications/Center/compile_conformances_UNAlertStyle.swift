// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNAlertStyle(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNAlertStyle.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNAlertStyle.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNAlertStyle.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNAlertStyle.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNAlertStyle.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNAlertStyle.self)
    r.record("compiles", true)
}
