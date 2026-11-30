// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c10_isEqual_root_non_numbers(_ r: Recorder) {
    let n = NSNumber(value: Int(1))
    r.record("string", n.isEqual("1"))
    let swiftInt: Int = 1
    r.record("swiftInt", n.isEqual(swiftInt as Any))
    var one: Int = 1
    let v = withUnsafeBytes(of: &one) { NSValue(bytes: $0.baseAddress!, objCType: n.objCType) }
    r.record("value", n.isEqual(v))
}
