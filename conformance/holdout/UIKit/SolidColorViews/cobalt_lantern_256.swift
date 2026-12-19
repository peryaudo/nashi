// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_256(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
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
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 25.5, y: 43.5),
        CGPoint(x: 43.5, y: 53.5),
        CGPoint(x: 49.5, y: 41.5),
        CGPoint(x: 51.5, y: 19.5),
        CGPoint(x: 63.5, y: 33.5),
        CGPoint(x: 63.5, y: 67.5),
        CGPoint(x: 73.5, y: 41.5),
        CGPoint(x: 81.5, y: 53.5),
        CGPoint(x: 99.5, y: 43.5),
        CGPoint(x: 109.5, y: 83.5),
    ])
}
