// SPDX-License-Identifier: Apache-2.0
// G4: which dash-separated fields of two reads repeat and which differ.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g4_field_repetition(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let a = p.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    let b = p.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    r.record("counts", [a.count, b.count])
    var same: [Bool] = []
    for i in 0..<min(a.count, b.count) { same.append(a[i] == b[i]) }
    r.record("field_same", same)
    r.record("pid_field_length", a.count > 5 ? a[5].count : -1)
}
