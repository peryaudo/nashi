// SPDX-License-Identifier: Apache-2.0
// G2: the field count, the length of each field and whether each is upper-case hexadecimal.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_g2_shape(_ r: Recorder) {
    let s = ProcessInfo.processInfo.globallyUniqueString
    let f = s.split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    r.record("fields", f.count)
    r.record("lengths", f.map { $0.count })
    r.record("upper_hex", f.map { $0.allSatisfy { $0.isHexDigit && !$0.isLowercase } })
}
