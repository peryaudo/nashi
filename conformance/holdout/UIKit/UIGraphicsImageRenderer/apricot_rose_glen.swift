// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_apricot_rose_glen(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    _ = renderer.image { c in
        let cg = c.cgContext
        for method in 0..<3 {
            cg.beginPath()
            cg.move(to: CGPoint(x: 1, y: 1))
            cg.addLine(to: CGPoint(x: 3, y: 6))
            let box = CGRect(x: 5, y: 5, width: 10, height: 10)
            if method == 0 { c.fill(box) }
            if method == 1 { c.stroke(box) }
            if method == 2 { c.clip(to: box) }
            r.record(String(method), cg.isPathEmpty)
        }
    }
}
