// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_intersection_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 38, y: 8, width: 40, height: 34))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: -24, y: -8, width: 78, height: 50))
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
        CGPoint(x: 37.5, y: 31.5),
        CGPoint(x: 55.5, y: 37.5),
        CGPoint(x: 79.5, y: 43.5),
        CGPoint(x: 99.5, y: 41.5),
        CGPoint(x: 113.5, y: 31.5),
    ])
}
