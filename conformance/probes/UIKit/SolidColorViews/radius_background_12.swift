// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_background_12(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 26, y: 20, width: 36, height: 60))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 30
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 27.5, y: 21.5),
        CGPoint(x: 29.5, y: 23.5),
        CGPoint(x: 29.5, y: 32.5),
        CGPoint(x: 43.5, y: 49.5),
        CGPoint(x: 55.5, y: 27.5),
        CGPoint(x: 91.5, y: 29.5),
    ])
}
