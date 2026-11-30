// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_k8_value_of_result_types(_ r: Recorder) {
    let rangeValue = NSValue(range: NSRange(location: 3, length: 9))
    let range: NSRange? = rangeValue.value(of: NSRange.self)
    r.record("rangeLocation", range.map { $0.location })
    r.record("rangeLength", range.map { $0.length })
    var x: Int32 = 11
    let v = withUnsafeBytes(of: &x) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    let i: Int32? = v.value(of: Int32.self)
    r.record("int32", i.map { Int($0) })
}
