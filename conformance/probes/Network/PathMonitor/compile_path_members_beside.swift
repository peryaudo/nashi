// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_path_members_beside(_ r: Recorder) {
    let _: (NWInterface.InterfaceType) -> NWPathMonitor = NWPathMonitor.init(requiredInterfaceType:)
    let _: ([NWInterface.InterfaceType]) -> NWPathMonitor = NWPathMonitor.init(prohibitedInterfaceTypes:)
    let _: (NWPath, NWInterface.InterfaceType) -> Bool = { $0.usesInterfaceType($1) }
    let _: (NWPath) -> [NWInterface] = { $0.availableInterfaces }
    let _: (NWPath) -> [NWEndpoint] = { $0.gateways }
    let _: (NWPath) -> [Bool] = {
        [$0.supportsIPv4, $0.supportsIPv6, $0.supportsDNS, $0.isConstrained, $0.isExpensive]
    }
    let _: (NWPath) -> [NWEndpoint?] = { [$0.localEndpoint, $0.remoteEndpoint] }
    func requireValue<T: Equatable & Hashable & Sendable & SendableMetatype>(_: T.Type) {}
    if #available(iOS 14.2, *) {
        let _: (NWPath) -> NWPath.UnsatisfiedReason = { $0.unsatisfiedReason }
        let _: [NWPath.UnsatisfiedReason] = [
            .cellularDenied, .localNetworkDenied, .notAvailable, .vpnInactive, .wifiDenied,
        ]
        requireValue(NWPath.UnsatisfiedReason.self)
    }
    if #available(iOS 26.0, *) {
        let _: (NWPath) -> Bool = { $0.isUltraConstrained }
        let _: (NWPath) -> NWPath.LinkQuality = { $0.linkQuality }
        let _: [NWPath.LinkQuality] = [.good, .minimal, .moderate, .unknown]
        requireValue(NWPath.LinkQuality.self)
    }
    r.record("compiles", true)
}
