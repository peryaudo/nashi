// SPDX-License-Identifier: Apache-2.0
// M2: physicalMemory is the same on a later read, after the process is renamed.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m2_memory_across_reads(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let original = p.processName
    let first = p.physicalMemory
    p.processName = "nashi-memory"
    let second = p.physicalMemory
    p.processName = original
    r.record("same", first == second)
}
