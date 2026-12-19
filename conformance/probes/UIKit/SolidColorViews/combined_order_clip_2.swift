// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_order_clip_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 36, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    let v3 = UIView(frame: CGRect(x: 18, y: 32, width: 58, height: 46))
    v3.backgroundColor = .green
    root.addSubview(v3)
    root.bringSubviewToFront(v1)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 96.5, y: 52.5),
        CGPoint(x: 83.5, y: 52.5),
        CGPoint(x: 72.5, y: 52.5),
        CGPoint(x: 50.5, y: 52.5),
        CGPoint(x: 23.5, y: 52.5),
        CGPoint(x: 110.5, y: 85.5),
    ])
}
