// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_color_transform_radius_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.75)
    v1.layer.cornerRadius = 20
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 33.5, y: 69.5),
        CGPoint(x: 39.5, y: 67.5),
        CGPoint(x: 45.5, y: 59.5),
        CGPoint(x: 53.5, y: 31.5),
        CGPoint(x: 59.5, y: 49.5),
        CGPoint(x: 67.5, y: 75.5),
        CGPoint(x: 73.5, y: 79.5),
        CGPoint(x: 81.5, y: 55.5),
        CGPoint(x: 103.5, y: 83.5),
    ])
}
