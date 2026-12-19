// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_320(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.layer.cornerRadius = 20
    v1.clipsToBounds = true
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    let v3 = UIView(frame: CGRect(x: 43, y: -8, width: 34, height: 32))
    v3.backgroundColor = .yellow
    v1.addSubview(v3)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 19.5, y: 87.5),
        CGPoint(x: 25.5, y: 43.5),
        CGPoint(x: 27.5, y: 63.5),
        CGPoint(x: 29.5, y: 33.5),
        CGPoint(x: 29.5, y: 55.5),
        CGPoint(x: 35.5, y: 29.5),
        CGPoint(x: 45.5, y: 71.5),
        CGPoint(x: 47.5, y: 33.5),
        CGPoint(x: 53.5, y: 51.5),
        CGPoint(x: 65.5, y: 65.5),
        CGPoint(x: 69.5, y: 77.5),
        CGPoint(x: 75.5, y: 81.5),
        CGPoint(x: 77.5, y: 67.5),
        CGPoint(x: 79.5, y: 37.5),
        CGPoint(x: 81.5, y: 31.5),
        CGPoint(x: 85.5, y: 57.5),
        CGPoint(x: 87.5, y: 29.5),
        CGPoint(x: 87.5, y: 45.5),
        CGPoint(x: 89.5, y: 71.5),
        CGPoint(x: 95.5, y: 45.5),
        CGPoint(x: 101.5, y: 27.5),
        CGPoint(x: 101.5, y: 61.5),
        CGPoint(x: 105.5, y: 45.5),
    ])
}
