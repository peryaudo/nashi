// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_monitor_members(_ r: Recorder) {
    let _: () -> NWPathMonitor = NWPathMonitor.init
    let _: (NWPathMonitor) -> (DispatchQueue) -> Void = NWPathMonitor.start(queue:)
    let _: (NWPathMonitor) -> () -> Void = NWPathMonitor.cancel
    let _: (NWPathMonitor) -> NWPath = { $0.currentPath }
    let _: ReferenceWritableKeyPath<NWPathMonitor, (@Sendable (NWPath) -> Void)?> = \.pathUpdateHandler
    let _: KeyPath<NWPath, NWPath.Status> = \.status
    r.record("compiles", true)
}
