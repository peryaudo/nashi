// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_248(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 29, y: 22, width: 60, height: 36))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 30
    let v2 = UIView(frame: CGRect(x: -8, y: -8, width: 76, height: 52))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 25.5, y: 61.5),
        CGPoint(x: 30.5, y: 23.5),
        CGPoint(x: 35.5, y: 29.5),
        CGPoint(x: 41.5, y: 25.5),
        CGPoint(x: 59.5, y: 39.5),
        CGPoint(x: 85.5, y: 25.5),
        CGPoint(x: 103.5, y: 85.5),
    ])
}
