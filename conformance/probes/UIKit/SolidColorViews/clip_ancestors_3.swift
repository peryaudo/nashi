// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_ancestors_3(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 38, y: 12, width: 40, height: 36))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: -12, y: 18, width: 48, height: 44))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    v1.clipsToBounds = true
    v2.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    r.record("clip_2", [v2.clipsToBounds, v2.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 83.5),
        CGPoint(x: 47.5, y: 41.5),
        CGPoint(x: 61.5, y: 61.5),
        CGPoint(x: 69.5, y: 85.5),
        CGPoint(x: 77.5, y: 45.5),
        CGPoint(x: 77.5, y: 63.5),
        CGPoint(x: 97.5, y: 61.5),
        CGPoint(x: 99.5, y: 45.5),
    ])
}
