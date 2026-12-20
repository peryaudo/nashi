// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_nsvalue_cgrectvalue_larger(_ r: Recorder) {
    let source: (Double, Double, Double, Double, Double) = (-7.25, -3.5, 12.75, 4.5, 8.25)
    let value = withUnsafeBytes(of: source) {
        NSValue(bytes: $0.baseAddress!, objCType: "{NashiFive=ddddd}")
    }
    let rect: CGRect = value.cgRectValue
    r.record("x", Double(rect.origin.x))
    r.record("y", Double(rect.origin.y))
    r.record("width", Double(rect.size.width))
    r.record("height", Double(rect.size.height))
}
