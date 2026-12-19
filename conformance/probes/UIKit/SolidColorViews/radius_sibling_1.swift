// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_sibling_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 12, y: 12, width: 62, height: 52))
    v1.backgroundColor = .green
    root.addSubview(v1)
    v1.layer.cornerRadius = 16
    let v2 = UIView(frame: CGRect(x: 26, y: 20, width: 40, height: 40))
    v2.backgroundColor = .red
    root.addSubview(v2)
    v2.layer.cornerRadius = 16
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 19.5, y: 25.5),
        CGPoint(x: 45.5, y: 39.5),
        CGPoint(x: 63.5, y: 57.5),
        CGPoint(x: 71.5, y: 61.5),
        CGPoint(x: 95.5, y: 75.5),
    ])
}
