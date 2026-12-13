// SPDX-License-Identifier: Apache-2.0
// G2: the field count, fixed field lengths, upper-case hexadecimal and the decimal process-identifier field.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g2_shape(_ r: Recorder) {
    let s = ProcessInfo.processInfo.globallyUniqueString
    let f = s.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    r.record("fields", f.count)
    r.record("leading_lengths", f.prefix(5).map { $0.count })
    r.record("leading_upper_hex", f.prefix(5).allSatisfy { $0.allSatisfy { $0.isHexDigit && !$0.isLowercase } })
    if f.count >= 7 {
        r.record("pid_field_equals_pid", Int(f[5]) == Int(ProcessInfo.processInfo.processIdentifier))
        r.record("pid_field_unpadded", f[5] == String(Int(ProcessInfo.processInfo.processIdentifier)))
        r.record("pid_field_digits", f[5].allSatisfy { $0.isASCII && $0.isNumber })
        r.record("last_length", f[6].count)
        r.record("last_upper_hex", f[6].allSatisfy { $0.isHexDigit && !$0.isLowercase })
    }
}
