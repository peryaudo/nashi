// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_transform_radius_clip_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.layer.cornerRadius = 16
    v1.layer.masksToBounds = true
    v1.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    let v3 = UIView(frame: CGRect(x: 43, y: -8, width: 34, height: 32))
    v3.backgroundColor = .yellow
    v1.addSubview(v3)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 5.5, y: 45.5),
        CGPoint(x: 25.5, y: 45.5),
        CGPoint(x: 33.5, y: 27.5),
        CGPoint(x: 41.5, y: 51.5),
        CGPoint(x: 47.5, y: 27.5),
        CGPoint(x: 75.5, y: 27.5),
        CGPoint(x: 75.5, y: 33.5),
        CGPoint(x: 83.5, y: 55.5),
        CGPoint(x: 85.5, y: 35.5),
        CGPoint(x: 87.5, y: 27.5),
        CGPoint(x: 91.5, y: 21.5),
        CGPoint(x: 93.5, y: 27.5),
        CGPoint(x: 95.5, y: 43.5),
        CGPoint(x: 95.5, y: 55.5),
        CGPoint(x: 101.5, y: 33.5),
        CGPoint(x: 103.5, y: 83.5),
        CGPoint(x: 115.5, y: 31.5),
    ])
}
