// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_empty_zero_width_positive_clip(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 160, height: 150))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 45, y: 40, width: 0, height: 60))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -24, y: -24, width: 48, height: 108))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    v1.layer.cornerRadius = 32
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 160, height: 150)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 49.5, y: 44.5),
        CGPoint(x: 40.5, y: 44.5),
        CGPoint(x: 49.5, y: 95.5),
        CGPoint(x: 40.5, y: 95.5),
        CGPoint(x: 57.5, y: 70.5),
        CGPoint(x: 53.5, y: 27.5),
        CGPoint(x: 145.5, y: 135.5),
    ])
}
