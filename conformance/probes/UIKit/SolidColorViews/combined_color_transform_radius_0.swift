// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_color_transform_radius_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.25)
    v1.layer.cornerRadius = 12
    v1.transform = CGAffineTransform.identity.translatedBy(x: 12, y: 9)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 83.5),
        CGPoint(x: 35.5, y: 37.5),
        CGPoint(x: 47.5, y: 47.5),
        CGPoint(x: 63.5, y: 53.5),
        CGPoint(x: 79.5, y: 39.5),
        CGPoint(x: 79.5, y: 65.5),
        CGPoint(x: 95.5, y: 43.5),
        CGPoint(x: 43.5, y: 35.5),
        CGPoint(x: 100.5, y: 80.5),
    ])
}
