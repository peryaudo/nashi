// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_monitor_members_beside(_ r: Recorder) {
    let _: (NWInterface.InterfaceType) -> NWPathMonitor = NWPathMonitor.init(requiredInterfaceType:)
    let _: ([NWInterface.InterfaceType]) -> NWPathMonitor = NWPathMonitor.init(prohibitedInterfaceTypes:)
    let _: (NWPathMonitor) -> DispatchQueue? = { $0.queue }
    if #available(iOS 17.0, *) {
        func requireSequence<T: AsyncSequence>(_: T.Type) where T.Element == NWPath {}
        requireSequence(NWPathMonitor.self)
        func requireIterator<T: AsyncIteratorProtocol>(_: T.Type) where T.Element == NWPath {}
        requireIterator(NWPathMonitor.Iterator.self)
    }
    r.record("compiles", true)
}
