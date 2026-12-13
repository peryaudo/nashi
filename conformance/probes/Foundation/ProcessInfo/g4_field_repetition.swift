// SPDX-License-Identifier: Apache-2.0
// G4: two reads have seven fields, the sixth equals the current process identifier in decimal, and the whole strings differ.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g4_field_repetition(_ r: Recorder) {
    let p = ProcessInfo.processInfo
    let sa = p.globallyUniqueString
    let sb = p.globallyUniqueString
    let a = sa.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    let b = sb.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    r.record("counts", [a.count, b.count])
    let dec = String(p.processIdentifier)
    r.record("pid_field_decimal", [a.count > 5 && a[5] == dec, b.count > 5 && b[5] == dec])
    r.record("whole_strings_differ", sa != sb)
}
