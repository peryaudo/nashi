// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_offset_rotated(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: -12, width: 84, height: 72))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    v1.bounds.origin = CGPoint(x: 10, y: 7)
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 69.5),
        CGPoint(x: 19.5, y: 37.5),
        CGPoint(x: 47.5, y: 19.5),
        CGPoint(x: 61.5, y: 49.5),
        CGPoint(x: 73.5, y: 81.5),
        CGPoint(x: 83.5, y: 29.5),
        CGPoint(x: 87.5, y: 69.5),
        CGPoint(x: 99.5, y: 31.5),
        CGPoint(x: 105.5, y: 83.5),
    ])
}
