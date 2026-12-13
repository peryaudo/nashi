// SPDX-License-Identifier: Apache-2.0
// G6: the process-identifier field of globallyUniqueString against the plain decimal form of the pid (run-independent relations only).
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g6_pid_field_width(_ r: Recorder) {
    let pid = Int(ProcessInfo.processInfo.processIdentifier)
    let f = ProcessInfo.processInfo.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    let field = f.count > 5 ? f[5] : ""
    r.record("field_is_decimal_pid", field == String(pid))
    r.record("field_has_leading_zero", field.hasPrefix("0"))
    r.record("field_at_least_pid_digits", field.count >= String(pid).count)
    r.record("field_extra_width_over_pid_digits", field.count - String(pid).count)
    r.record("short_pid_field_unpadded", pid >= 10000 || field == String(pid))
}
