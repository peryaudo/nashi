// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_328(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.layer.masksToBounds = true
    v1.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    let v3 = UIView(frame: CGRect(x: 21, y: 34, width: 58, height: 46))
    v3.backgroundColor = .green
    root.addSubview(v3)
    root.sendSubviewToBack(v1)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 9.5, y: 47.5),
        CGPoint(x: 25.5, y: 75.5),
        CGPoint(x: 27.5, y: 47.5),
        CGPoint(x: 35.5, y: 29.5),
        CGPoint(x: 35.5, y: 71.5),
        CGPoint(x: 45.5, y: 53.5),
        CGPoint(x: 73.5, y: 37.5),
        CGPoint(x: 85.5, y: 41.5),
        CGPoint(x: 97.5, y: 39.5),
        CGPoint(x: 109.5, y: 87.5),
    ])
}
