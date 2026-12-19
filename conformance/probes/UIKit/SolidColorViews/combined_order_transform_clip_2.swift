// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_order_transform_clip_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    let v3 = UIView(frame: CGRect(x: 18, y: 32, width: 58, height: 46))
    v3.backgroundColor = .green
    root.addSubview(v3)
    root.bringSubviewToFront(v1)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 23.5, y: 41.5),
        CGPoint(x: 23.5, y: 61.5),
        CGPoint(x: 23.5, y: 71.5),
        CGPoint(x: 25.5, y: 53.5),
        CGPoint(x: 27.5, y: 27.5),
        CGPoint(x: 33.5, y: 27.5),
        CGPoint(x: 33.5, y: 63.5),
        CGPoint(x: 33.5, y: 69.5),
        CGPoint(x: 39.5, y: 61.5),
        CGPoint(x: 41.5, y: 27.5),
        CGPoint(x: 47.5, y: 19.5),
        CGPoint(x: 51.5, y: 49.5),
        CGPoint(x: 63.5, y: 75.5),
        CGPoint(x: 71.5, y: 51.5),
        CGPoint(x: 83.5, y: 29.5),
        CGPoint(x: 83.5, y: 43.5),
        CGPoint(x: 103.5, y: 83.5),
    ])
}
