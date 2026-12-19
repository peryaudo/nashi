// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_nonfinite_negative_infinity_clip(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 26, y: 20, width: 40, height: 40))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -8, y: -8, width: 56, height: 56))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    v1.layer.cornerRadius = -.infinity
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 46.5, y: 40.5),
        CGPoint(x: 28.5, y: 22.5),
        CGPoint(x: 29.5, y: 40.5),
        CGPoint(x: 20.5, y: 40.5),
        CGPoint(x: 100.5, y: 80.5),
    ])
}
