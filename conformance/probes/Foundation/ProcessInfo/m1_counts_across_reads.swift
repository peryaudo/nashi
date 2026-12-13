// SPDX-License-Identifier: Apache-2.0
// M1: the two processor counts are the same on a later read, after an activity.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_m1_counts_across_reads(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let first = [p.processorCount, p.activeProcessorCount]
    p.performActivity(options: .latencyCritical, reason: "counts") {}
    r.record("same", first == [p.processorCount, p.activeProcessorCount])
}
