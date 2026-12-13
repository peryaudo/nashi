// SPDX-License-Identifier: Apache-2.0
// M1: processorCount >= activeProcessorCount >= 1.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m1_counts_relation(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    r.record("count_ge_active", p.processorCount >= p.activeProcessorCount)
    r.record("active_ge_1", p.activeProcessorCount >= 1)
}
