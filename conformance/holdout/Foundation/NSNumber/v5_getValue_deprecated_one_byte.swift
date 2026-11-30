// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v5_getValue_deprecated_one_byte(_ r: Recorder) {
    let v_source: UInt8 = 171
    let v = withUnsafeBytes(of: v_source) { NSValue(bytes: $0.baseAddress!, objCType: "C") }
    var plain: UInt8 = 0
    withUnsafeMutableBytes(of: &plain) { v.getValue($0.baseAddress!) }
    var sized: UInt8 = 0
    withUnsafeMutableBytes(of: &sized) { v.getValue($0.baseAddress!, size: $0.count) }
    r.record("plain", Int(plain))
    r.record("sized", Int(sized))
}
