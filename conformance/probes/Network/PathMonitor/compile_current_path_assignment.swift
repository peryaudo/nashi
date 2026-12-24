// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_current_path_assignment(_ r: Recorder) {
    let _: (NWPathMonitor, NWPath) -> Void = { $0.currentPath = $1 }
    r.record("compiles", true)
}
