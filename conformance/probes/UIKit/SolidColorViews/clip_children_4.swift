// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_clip_children_4(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.clipsToBounds = true
    let v2 = UIView(frame: CGRect(x: -14, y: 10, width: 38, height: 26))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 36, y: 10, width: 38, height: 26))
    v3.backgroundColor = .green
    v1.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 12, y: -14, width: 32, height: 32))
    v4.backgroundColor = .yellow
    v1.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 12, y: 34, width: 32, height: 30))
    v5.backgroundColor = .magenta
    v1.addSubview(v5)
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 23.5, y: 41.5),
        CGPoint(x: 39.5, y: 51.5),
        CGPoint(x: 45.5, y: 39.5),
        CGPoint(x: 49.5, y: 17.5),
        CGPoint(x: 49.5, y: 81.5),
        CGPoint(x: 59.5, y: 31.5),
        CGPoint(x: 59.5, y: 49.5),
        CGPoint(x: 59.5, y: 65.5),
        CGPoint(x: 69.5, y: 39.5),
        CGPoint(x: 79.5, y: 51.5),
        CGPoint(x: 97.5, y: 41.5),
        CGPoint(x: 103.5, y: 83.5),
    ])
}
