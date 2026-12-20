// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_conformances_UNNotificationPresentationOptions(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNNotificationPresentationOptions.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNNotificationPresentationOptions.self)
    func requireExpressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_: T.Type) {}
    requireExpressibleByArrayLiteral(UNNotificationPresentationOptions.self)
    func requireOptionSet<T: OptionSet>(_: T.Type) {}
    requireOptionSet(UNNotificationPresentationOptions.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNNotificationPresentationOptions.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNNotificationPresentationOptions.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNNotificationPresentationOptions.self)
    func requireSetAlgebra<T: SetAlgebra>(_: T.Type) {}
    requireSetAlgebra(UNNotificationPresentationOptions.self)
    r.record("compiles", true)
}
