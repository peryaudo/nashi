// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v8_raw_root_equality_equal_pair(_ r: Recorder) {
    let a_source: Int32 = 5
    let a = withUnsafeBytes(of: a_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    let b_source: Int32 = 5
    let b = withUnsafeBytes(of: b_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    r.record("isEqual", a.isEqual(b))
    r.record("equal", a == b)
    r.record("hashEqual", a.hash == b.hash)
}
