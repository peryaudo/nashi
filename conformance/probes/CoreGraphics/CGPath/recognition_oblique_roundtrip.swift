// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func points(_ path: CGPath) -> [CGPoint] {
    var result: [CGPoint] = []
    path.applyWithBlock { pointer in
        let element = pointer.pointee
        if element.type == .moveToPoint || element.type == .addLineToPoint {
            result.append(element.points[0])
        }
    }
    return result
}

func probe_CoreGraphics_CGPath_recognition_oblique_roundtrip(_ r: Recorder) {
    let original = CGPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40), transform: nil)
    var rotation = CGAffineTransform(rotationAngle: .pi / 6)
    var inverse = rotation.inverted()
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
    r.record("restoredPoints", points(restored).map { [Double($0.x), Double($0.y)] })
    // Tells a rounding difference in the coordinates apart from a difference in the path itself.
    r.record("restoredPointsExact", points(restored) == points(original))
}
