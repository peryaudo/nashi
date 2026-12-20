// SPDX-License-Identifier: Apache-2.0
import UserNotifications
import ProbeKit

@MainActor
func probe_UserNotifications_FirstAppInventory_compile_conformances_UNAuthorizationOptions(_ r: Recorder) {
    func requireBitwiseCopyable<T: BitwiseCopyable>(_: T.Type) {}
    requireBitwiseCopyable(UNAuthorizationOptions.self)
    func requireEquatable<T: Equatable>(_: T.Type) {}
    requireEquatable(UNAuthorizationOptions.self)
    func requireExpressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_: T.Type) {}
    requireExpressibleByArrayLiteral(UNAuthorizationOptions.self)
    func requireOptionSet<T: OptionSet>(_: T.Type) {}
    requireOptionSet(UNAuthorizationOptions.self)
    func requireRawRepresentable<T: RawRepresentable>(_: T.Type) {}
    requireRawRepresentable(UNAuthorizationOptions.self)
    func requireSendable<T: Sendable>(_: T.Type) {}
    requireSendable(UNAuthorizationOptions.self)
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireSendableMetatype(UNAuthorizationOptions.self)
    func requireSetAlgebra<T: SetAlgebra>(_: T.Type) {}
    requireSetAlgebra(UNAuthorizationOptions.self)
    r.record("compiles", true)
}
