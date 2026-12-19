// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_hit_alpha_threshold(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 90, height: 90))
    let child = UIView(frame: root.bounds)
    root.addSubview(child)
    let p = CGPoint(x: 20, y: 20)
    let values: [CGFloat] = [0, 0.005, 0.0099, 0.01, 0.011, 1]
    r.record("childHits", values.map { value in
        child.alpha = value
        return root.hitTest(p, with: nil) === child
    })
    r.record("directHits", values.map { value in
        child.alpha = value
        return child.hitTest(p, with: nil) === child
    })
}
