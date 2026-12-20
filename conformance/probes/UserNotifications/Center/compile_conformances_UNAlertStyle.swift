// SPDX-License-Identifier: Apache-2.0
import Foundation
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_Center_compile_conformances_UNAlertStyle(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNAlertStyle:BitwiseCopyable.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNAlertStyle:BitwiseCopyable.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNAlertStyle:BitwiseCopyable.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNAlertStyle:BitwiseCopyable.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNAlertStyle:BitwiseCopyable.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNAlertStyle:BitwiseCopyable.self)
    r.record("compiles", true)
}
