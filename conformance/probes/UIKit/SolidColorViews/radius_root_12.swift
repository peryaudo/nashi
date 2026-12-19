// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_root_12(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    root.layer.cornerRadius = 12
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 49.5, y: 49.5),
        CGPoint(x: 1.5, y: 1.5),
        CGPoint(x: 1.5, y: 98.5),
        CGPoint(x: 118.5, y: 1.5),
        CGPoint(x: 118.5, y: 98.5),
    ])
}
