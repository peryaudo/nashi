// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v8_raw_root_equality_nil_and_string(_ r: Recorder) {
    let a_source: Int32 = 5
    let a = withUnsafeBytes(of: a_source) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    r.record("nil", a.isEqual(nil))
    r.record("string", a.isEqual("5"))
}
