// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_marble_sparrow_harbor(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 172, height: 164))
    root.backgroundColor = .green
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 53, y: 50, width: 0, height: 0))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -24, y: -24, width: 48, height: 48))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    v1.layer.cornerRadius = 32
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 172, height: 164)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 57.5, y: 54.5),
        CGPoint(x: 48.5, y: 54.5),
        CGPoint(x: 57.5, y: 45.5),
        CGPoint(x: 48.5, y: 45.5),
        CGPoint(x: 69.5, y: 66.5),
        CGPoint(x: 36.5, y: 33.5),
        CGPoint(x: 157.5, y: 149.5),
    ])
}
