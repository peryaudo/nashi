// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_nested_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 8, y: 7, width: 90, height: 80))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 12
    let v2 = UIView(frame: CGRect(x: 8, y: 7, width: 75, height: 65))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v2.layer.cornerRadius = 12
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 11.5, y: 19.5),
        CGPoint(x: 47.5, y: 45.5),
        CGPoint(x: 109.5, y: 11.5),
        CGPoint(x: 9.5, y: 8.5),
        CGPoint(x: 17.5, y: 15.5),
    ])
}
