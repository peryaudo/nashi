// SPDX-License-Identifier: Apache-2.0
// G2: whether the sixth field of the string reads as the process identifier in decimal or in hexadecimal.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g2_contains_pid(_ r: Recorder) {
    let s = ProcessInfo.processInfo.globallyUniqueString
    let pid = Int(ProcessInfo.processInfo.processIdentifier)
    let f = s.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    let field = f.count > 5 ? f[5] : ""
    r.record("decimal", Int(field, radix: 10) == pid)
    r.record("hex", Int(field, radix: 16) == pid)
}
