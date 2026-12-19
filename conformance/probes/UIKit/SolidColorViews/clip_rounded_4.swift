// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_rounded_4(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 26, y: 20, width: 60, height: 36))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 30
    let v2 = UIView(frame: CGRect(x: -8, y: -8, width: 76, height: 52))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 27.5, y: 21.5),
        CGPoint(x: 29.5, y: 23.5),
        CGPoint(x: 38.5, y: 23.5),
        CGPoint(x: 55.5, y: 37.5),
        CGPoint(x: 79.5, y: 27.5),
        CGPoint(x: 89.5, y: 59.5),
        CGPoint(x: 101.5, y: 81.5),
    ])
}
