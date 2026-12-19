// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_236(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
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
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 19.5, y: 87.5),
        CGPoint(x: 49.5, y: 43.5),
        CGPoint(x: 65.5, y: 63.5),
        CGPoint(x: 71.5, y: 87.5),
        CGPoint(x: 79.5, y: 47.5),
        CGPoint(x: 79.5, y: 65.5),
        CGPoint(x: 99.5, y: 63.5),
        CGPoint(x: 101.5, y: 47.5),
    ])
}
