// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_nsvalue_cgrectvalue_rect(_ r: Recorder) {
    let source = CGRect(x: -7.25, y: -3.5, width: 12.75, height: 4.5)
    let value = withUnsafeBytes(of: source) {
        NSValue(bytes: $0.baseAddress!, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}")
    }
    let rect: CGRect = value.cgRectValue
    r.record("x", Double(rect.origin.x))
    r.record("y", Double(rect.origin.y))
    r.record("width", Double(rect.size.width))
    r.record("height", Double(rect.size.height))
}
