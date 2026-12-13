// SPDX-License-Identifier: Apache-2.0
// G2: whether the sixth field of the string reads as the process identifier in decimal or in hexadecimal.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g2_contains_pid(_ r: Recorder) {
    let s = ProcessInfo.processInfo.globallyUniqueString
    let pid = Int(ProcessInfo.processInfo.processIdentifier)
    let f = s.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    let field = f.count > 5 ? f[5] : ""
    let dec = String(pid)
    let hex = String(pid, radix: 16, uppercase: true)
    r.record("decimal_text", field == dec)
    r.record("hex_text_if_distinguishable", dec != hex && field == hex)
    r.record("no_padding", field.count == dec.count)
}
