// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_transform_radius_clip_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.layer.cornerRadius = 12
    v1.clipsToBounds = true
    v1.transform = CGAffineTransform.identity.translatedBy(x: 12, y: 9)
    let v3 = UIView(frame: CGRect(x: 43, y: -8, width: 34, height: 32))
    v3.backgroundColor = .yellow
    v1.addSubview(v3)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 15.5, y: 15.5),
        CGPoint(x: 23.5, y: 43.5),
        CGPoint(x: 35.5, y: 41.5),
        CGPoint(x: 35.5, y: 51.5),
        CGPoint(x: 37.5, y: 31.5),
        CGPoint(x: 39.5, y: 69.5),
        CGPoint(x: 49.5, y: 41.5),
        CGPoint(x: 51.5, y: 55.5),
        CGPoint(x: 71.5, y: 55.5),
        CGPoint(x: 77.5, y: 29.5),
        CGPoint(x: 79.5, y: 39.5),
        CGPoint(x: 83.5, y: 63.5),
        CGPoint(x: 87.5, y: 37.5),
        CGPoint(x: 87.5, y: 51.5),
        CGPoint(x: 93.5, y: 21.5),
        CGPoint(x: 93.5, y: 29.5),
        CGPoint(x: 95.5, y: 43.5),
        CGPoint(x: 95.5, y: 53.5),
        CGPoint(x: 95.5, y: 63.5),
        CGPoint(x: 113.5, y: 31.5),
        CGPoint(x: 43.5, y: 35.5),
        CGPoint(x: 100.5, y: 80.5),
        CGPoint(x: 100.5, y: 35.5),
    ])
}
