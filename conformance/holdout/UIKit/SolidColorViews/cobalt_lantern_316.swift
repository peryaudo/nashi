// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_316(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    v1.layer.cornerRadius = 16
    v1.layer.masksToBounds = true
    let v3 = UIView(frame: CGRect(x: 43, y: -8, width: 34, height: 32))
    v3.backgroundColor = .yellow
    v1.addSubview(v3)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 27.5, y: 45.5),
        CGPoint(x: 35.5, y: 29.5),
        CGPoint(x: 47.5, y: 53.5),
        CGPoint(x: 79.5, y: 61.5),
        CGPoint(x: 83.5, y: 39.5),
        CGPoint(x: 89.5, y: 29.5),
        CGPoint(x: 101.5, y: 27.5),
        CGPoint(x: 109.5, y: 83.5),
    ])
}
