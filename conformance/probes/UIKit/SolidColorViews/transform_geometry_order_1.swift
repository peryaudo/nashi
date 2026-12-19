// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_geometry_order_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 35, y: 30, width: 44, height: 32))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 4, width: 16, height: 12))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    v1.bounds.size = CGSize(width: 48, height: 36)
    v1.center = CGPoint(x: 60, y: 50)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 19.5, y: 19.5),
        CGPoint(x: 45.5, y: 43.5),
        CGPoint(x: 51.5, y: 39.5),
        CGPoint(x: 59.5, y: 37.5),
        CGPoint(x: 69.5, y: 53.5),
        CGPoint(x: 69.5, y: 71.5),
        CGPoint(x: 79.5, y: 35.5),
    ])
}
