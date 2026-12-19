// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_color_transform_radius_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 6, width: 36, height: 36))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    v2.layer.cornerRadius = 16
    v1.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 34.5, y: 37.5),
        CGPoint(x: 85.5, y: 60.5),
        CGPoint(x: 57.5, y: 48.5),
        CGPoint(x: 20.5, y: 49.5),
        CGPoint(x: 97.5, y: 49.5),
        CGPoint(x: 10.5, y: 10.5),
    ])
}
