// SPDX-License-Identifier: Apache-2.0
// G6: width and leading character of the process-identifier field against the decimal digit count of the pid.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g6_pid_field_width(_ r: Recorder) {
    let pid = Int(ProcessInfo.processInfo.processIdentifier)
    let f = ProcessInfo.processInfo.globallyUniqueString.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    let field = f.count > 5 ? f[5] : ""
    r.record("pid_digits", String(pid).count)
    r.record("field_width", field.count)
    r.record("leading_zero", field.hasPrefix("0"))
    r.record("field_is_decimal_pid", field == String(pid))
    r.record("padded_to_five", field == String(format: "%05d", pid))
}
