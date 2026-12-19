// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_translucent_12(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 26, y: 20, width: 40, height: 40))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v1)
    v1.layer.cornerRadius = 12
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 45.5, y: 39.5),
        CGPoint(x: 91.5, y: 71.5),
        CGPoint(x: 27.5, y: 21.5),
        CGPoint(x: 27.5, y: 58.5),
        CGPoint(x: 64.5, y: 21.5),
        CGPoint(x: 64.5, y: 58.5),
    ])
}
