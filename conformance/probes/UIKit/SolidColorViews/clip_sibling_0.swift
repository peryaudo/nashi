// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_sibling_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 8, y: 10, width: 30, height: 24))
    v1.backgroundColor = .green
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v2.backgroundColor = .red
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: -14, y: -14, width: 38, height: 34))
    v3.backgroundColor = .blue
    v2.addSubview(v3)
    v2.clipsToBounds = true
    r.record("clip_2", [v2.clipsToBounds, v2.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 11.5, y: 13.5),
        CGPoint(x: 23.5, y: 19.5),
        CGPoint(x: 33.5, y: 29.5),
        CGPoint(x: 45.5, y: 17.5),
        CGPoint(x: 45.5, y: 35.5),
        CGPoint(x: 71.5, y: 51.5),
        CGPoint(x: 103.5, y: 83.5),
    ])
}
