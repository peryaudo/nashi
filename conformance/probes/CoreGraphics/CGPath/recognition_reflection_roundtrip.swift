// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_recognition_reflection_roundtrip(_ r: Recorder) {
    let original = CGPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40), transform: nil)
    var reflection = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 0, ty: 0)
    guard let reflected = original.mutableCopy(using: &reflection),
          let restored = reflected.mutableCopy(using: &reflection) else {
        r.record("exists", false)
        return
    }
    r.record("exists", true)
    r.record("reflectedRecognized", reflected.isRect(nil))
    var output = CGRect(x: 1, y: 2, width: 3, height: 4)
    r.record("restoredRecognized", restored.isRect(&output))
    r.record("output", [Double(output.origin.x), Double(output.origin.y), Double(output.size.width), Double(output.size.height)])
    r.record("restoredEqual", restored == original)
    r.record("hashAgrees", restored == original ? restored.hashValue == original.hashValue : true)
}
