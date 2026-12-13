// SPDX-License-Identifier: Apache-2.0
// Holdout: several uptime reads never go down.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_uptime_order(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let reads = (0..<20).map { _ in p.systemUptime }
    r.record("ordered", zip(reads, reads.dropFirst()).allSatisfy { $0 <= $1 })
}
