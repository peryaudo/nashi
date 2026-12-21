// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_recognition_rotation_roundtrip(_ r: Recorder) {
    let original = CGPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40), transform: nil)
    // Exact quarter-turn matrices avoid coordinate differences from sine and cosine rounding.
    var rotation = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)
    var inverse = CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: 0)
    guard let rotated = original.mutableCopy(using: &rotation),
          let restored = rotated.mutableCopy(using: &inverse) else {
        r.record("exists", false)
        return
    }
    r.record("exists", true)
    r.record("rotatedRecognized", rotated.isRect(nil))
    var output = CGRect(x: 1, y: 2, width: 3, height: 4)
    r.record("restoredRecognized", restored.isRect(&output))
    r.record("output", [Double(output.origin.x), Double(output.origin.y), Double(output.size.width), Double(output.size.height)])
    r.record("restoredEqual", restored == original)
    r.record("hashAgrees", restored == original ? restored.hashValue == original.hashValue : true)
}
