// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v7_raw_isEqual_signedness(_ r: Recorder) {
    let a_source: Int32 = 5
    let a = withUnsafeBytes(of: a_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    let b_source: Int32 = 5
    let b = withUnsafeBytes(of: b_source) { NSValue(bytes: $0.baseAddress!, objCType: "I") }
    r.record("isEqual", a.isEqual(to: b))
    r.record("objCTypes", [String(cString: a.objCType), String(cString: b.objCType)])
}
