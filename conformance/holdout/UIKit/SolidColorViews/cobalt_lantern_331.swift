// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_331(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: -12, width: 84, height: 72))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    v1.bounds.origin = CGPoint(x: 10, y: 7)
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 19.5, y: 69.5),
        CGPoint(x: 21.5, y: 41.5),
        CGPoint(x: 35.5, y: 71.5),
        CGPoint(x: 51.5, y: 21.5),
        CGPoint(x: 63.5, y: 51.5),
        CGPoint(x: 75.5, y: 83.5),
        CGPoint(x: 87.5, y: 31.5),
        CGPoint(x: 101.5, y: 31.5),
        CGPoint(x: 111.5, y: 65.5),
    ])
}
