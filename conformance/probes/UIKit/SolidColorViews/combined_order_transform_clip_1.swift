// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_order_transform_clip_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.layer.masksToBounds = true
    v1.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    let v3 = UIView(frame: CGRect(x: 48, y: 25, width: 30, height: 24))
    v3.backgroundColor = .green
    root.addSubview(v3)
    root.sendSubviewToBack(v1)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 9.5, y: 45.5),
        CGPoint(x: 20.5, y: 45.5),
        CGPoint(x: 33.5, y: 54.5),
        CGPoint(x: 53.5, y: 54.5),
        CGPoint(x: 55.5, y: 40.5),
        CGPoint(x: 85.5, y: 55.5),
        CGPoint(x: 98.5, y: 60.5),
        CGPoint(x: 110.5, y: 83.5),
    ])
}
