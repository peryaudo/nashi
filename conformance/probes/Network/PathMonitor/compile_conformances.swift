// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_conformances(_ r: Recorder) {
    func requireCopyable<T>(_: T.Type) {}
    func requireDebug<T: CustomDebugStringConvertible>(_: T.Type) {}
    func requireEquatable<T: Equatable>(_: T.Type) {}
    func requireHashable<T: Hashable>(_: T.Type) {}
    func requireSendable<T: Sendable>(_: T.Type) {}
    func requireSendableMetatype<T: SendableMetatype>(_: T.Type) {}
    requireCopyable(NWPathMonitor.self)
    requireDebug(NWPathMonitor.self)
    requireSendable(NWPathMonitor.self)
    requireSendableMetatype(NWPathMonitor.self)
    requireDebug(NWPath.self)
    requireEquatable(NWPath.self)
    requireSendable(NWPath.self)
    requireSendableMetatype(NWPath.self)
    requireEquatable(NWPath.Status.self)
    requireHashable(NWPath.Status.self)
    requireSendable(NWPath.Status.self)
    requireSendableMetatype(NWPath.Status.self)
    let _: (NWPath, NWPath) -> Bool = { $0 == $1 }
    let _: (NWPathMonitor) -> String = { $0.debugDescription }
    let _: (NWPath) -> String = { $0.debugDescription }
    r.record("compiles", true)
}
