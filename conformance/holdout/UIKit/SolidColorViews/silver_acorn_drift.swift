// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_silver_acorn_drift(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 132, height: 112))
    root.backgroundColor = .green
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 32, y: 24, width: 48, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -8, y: -8, width: 64, height: 64))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    v1.layer.cornerRadius = .infinity
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 132, height: 112)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 56.5, y: 48.5),
        CGPoint(x: 34.5, y: 26.5),
        CGPoint(x: 35.5, y: 48.5),
        CGPoint(x: 26.5, y: 48.5),
        CGPoint(x: 112.5, y: 92.5),
    ])
}
