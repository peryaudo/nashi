// SPDX-License-Identifier: Apache-2.0
// G1: two successive reads of globallyUniqueString differ.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g1_two_reads_differ(_ r: Recorder) {
    let a = ProcessInfo.processInfo.globallyUniqueString
    let b = ProcessInfo.processInfo.globallyUniqueString
    r.record("differ", a != b)
}
