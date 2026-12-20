// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_nsvalue_cgrectvalue_smaller_storage(_ r: Recorder) {
    let source: (Double, Double, Double) = (-7.25, -3.5, 12.75)
    let value = withUnsafeBytes(of: source) {
        NSValue(bytes: $0.baseAddress!, objCType: "{NashiTriple=ddd}")
    }
    var result: (Double, Double, Double) = (0, 0, 0)
    withUnsafeMutableBytes(of: &result) {
        value.getValue($0.baseAddress!, size: $0.count)
    }
    r.record("encoding", String(cString: value.objCType))
    r.record("size", MemoryLayout<(Double, Double, Double)>.size)
    r.record("contents", [result.0, result.1, result.2])
}
