// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_hidden_clip_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: -12, y: 12, width: 48, height: 30))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.layer.masksToBounds = true
    let v3 = UIView(frame: CGRect(x: 44, y: 24, width: 30, height: 26))
    v3.backgroundColor = .green
    v1.addSubview(v3)
    v3.isHidden = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 23.5, y: 53.5),
        CGPoint(x: 35.5, y: 53.5),
        CGPoint(x: 68.5, y: 65.5),
        CGPoint(x: 105.5, y: 85.5),
        CGPoint(x: 80.5, y: 58.5),
    ])
}
