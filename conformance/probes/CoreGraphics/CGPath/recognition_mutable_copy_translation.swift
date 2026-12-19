// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_recognition_mutable_copy_translation(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    let original = CGPath(rect: rect, transform: nil)
    var transform = CGAffineTransform(translationX: 7, y: -3)
    let answer = original.mutableCopy(using: &transform)
    r.record("exists", answer != nil)
    guard let p = answer else { return }
    let expected = CGPath(rect: CGRect(x: 17, y: 17, width: 30, height: 40), transform: nil)
    var output = CGRect(x: 1, y: 2, width: 3, height: 4)
    r.record("recognized", p.isRect(&output))
    r.record("output", [Double(output.origin.x), Double(output.origin.y), Double(output.size.width), Double(output.size.height)])
    r.record("nilPointer", p.isRect(nil))
    r.record("equalPlainRectangle", p == expected)
}
