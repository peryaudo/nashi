// SPDX-License-Identifier: Apache-2.0
// G3: two reads differ as whole strings; the process-identifier field is the same in both.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g3_changing_field(_ r: Recorder) {
    let a = ProcessInfo.processInfo.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false)
    let b = ProcessInfo.processInfo.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false)
    r.record("fields_equal_count", a.count == b.count)
    r.record("whole_differs", a.joined(separator: "-") != b.joined(separator: "-"))
    r.record("pid_field_same", a.count > 5 && b.count > 5 && a[5] == b[5])
}
