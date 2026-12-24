// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_status_cases(_ r: Recorder) {
    let statuses: [NWPath.Status] = [.satisfied, .unsatisfied, .requiresConnection]
    let _: (NWPath.Status) -> Int = { status in
        switch status {
        case .satisfied: return 0
        case .unsatisfied: return 1
        case .requiresConnection: return 2
        @unknown default: return 3
        }
    }
    r.record("compiles", statuses.count == 3)
}
