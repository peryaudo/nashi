// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_empty_zero_height_positive_background(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 160, height: 150))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 45, y: 40, width: 60, height: 0))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 32
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 160, height: 150)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 49.5, y: 44.5),
        CGPoint(x: 49.5, y: 35.5),
        CGPoint(x: 100.5, y: 44.5),
        CGPoint(x: 100.5, y: 35.5),
        CGPoint(x: 75.5, y: 52.5),
        CGPoint(x: 32.5, y: 48.5),
        CGPoint(x: 145.5, y: 135.5),
    ])
}
