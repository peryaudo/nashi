// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_rounded_5(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 26, y: 20, width: 40, height: 40))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = -12
    let v2 = UIView(frame: CGRect(x: -8, y: -8, width: 56, height: 56))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 45.5, y: 39.5),
        CGPoint(x: 69.5, y: 63.5),
        CGPoint(x: 95.5, y: 75.5),
        CGPoint(x: 27.5, y: 21.5),
        CGPoint(x: 27.5, y: 58.5),
        CGPoint(x: 64.5, y: 21.5),
        CGPoint(x: 64.5, y: 58.5),
    ])
}
