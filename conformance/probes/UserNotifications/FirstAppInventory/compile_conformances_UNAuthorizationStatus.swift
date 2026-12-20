// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_conformances_UNAuthorizationStatus(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNAuthorizationStatus.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNAuthorizationStatus.self)
    func requireHashable<T: Hashable>(_: T.Type) {}
    requireHashable(UNAuthorizationStatus.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNAuthorizationStatus.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNAuthorizationStatus.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNAuthorizationStatus.self)
    r.record("compiles", true)
}
