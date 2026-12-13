// SPDX-License-Identifier: Apache-2.0
// Holdout: physicalMemory read several times.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_memory_stable(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let reads = (0..<5).map { _ in p.physicalMemory }
    r.record("distinct", Set(reads).count)
}
