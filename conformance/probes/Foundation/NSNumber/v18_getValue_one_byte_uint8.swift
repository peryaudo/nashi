// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v18_getValue_one_byte_uint8(_ r: Recorder) {
    let source: UInt8 = 200
    let v = withUnsafeBytes(of: source) { NSValue(bytes: $0.baseAddress!, objCType: "C") }
    var out: UInt8 = 0
    withUnsafeMutableBytes(of: &out) { v.getValue($0.baseAddress!) }
    r.record("value", Int(out))
    r.record("objCType", String(cString: v.objCType))
}
