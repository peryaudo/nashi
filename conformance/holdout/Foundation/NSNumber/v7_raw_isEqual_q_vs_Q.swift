// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v7_raw_isEqual_q_vs_Q(_ r: Recorder) {
    let a_source: Int64 = 77
    let a = withUnsafeBytes(of: a_source) { NSValue(bytes: $0.baseAddress!, objCType: "q") }
    let b_source: Int64 = 77
    let b = withUnsafeBytes(of: b_source) { NSValue(bytes: $0.baseAddress!, objCType: "Q") }
    r.record("isEqual", a.isEqual(to: b))
    r.record("objCTypes", [String(cString: a.objCType), String(cString: b.objCType)])
}
