// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_ancestor_5(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 24, y: 18, width: 70, height: 60))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 14, y: 14, width: 40, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 4, y: 4, width: 14, height: 12))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    v2.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 45.5, y: 45.5),
        CGPoint(x: 51.5, y: 39.5),
        CGPoint(x: 67.5, y: 47.5),
        CGPoint(x: 67.5, y: 63.5),
        CGPoint(x: 73.5, y: 35.5),
        CGPoint(x: 83.5, y: 67.5),
        CGPoint(x: 105.5, y: 85.5),
    ])
}
