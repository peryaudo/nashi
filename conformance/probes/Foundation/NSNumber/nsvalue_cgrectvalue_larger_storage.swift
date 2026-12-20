// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_nsvalue_cgrectvalue_larger_storage(_ r: Recorder) {
    let source: (Double, Double, Double, Double, Double) = (-7.25, -3.5, 12.75, 4.5, 8.25)
    let value = withUnsafeBytes(of: source) {
        NSValue(bytes: $0.baseAddress!, objCType: "{NashiFive=ddddd}")
    }
    var result: (Double, Double, Double, Double, Double) = (0, 0, 0, 0, 0)
    withUnsafeMutableBytes(of: &result) {
        value.getValue($0.baseAddress!, size: $0.count)
    }
    r.record("encoding", String(cString: value.objCType))
    r.record("size", MemoryLayout<(Double, Double, Double, Double, Double)>.size)
    r.record("contents", [result.0, result.1, result.2, result.3, result.4])
}
