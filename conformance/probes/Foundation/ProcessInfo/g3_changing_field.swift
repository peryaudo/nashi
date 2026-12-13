// SPDX-License-Identifier: Apache-2.0
// G3: which hyphen-separated fields change between two reads.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g3_changing_field(_ r: Recorder) {
    let a = ProcessInfo.processInfo.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false)
    let b = ProcessInfo.processInfo.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false)
    r.record("fields_equal_count", a.count == b.count)
    r.record("changed", zip(a, b).map { $0 != $1 })
}
