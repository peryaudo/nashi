// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_nested_2(_ r: Recorder) {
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
    v2.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 43.5, y: 41.5),
        CGPoint(x: 49.5, y: 37.5),
        CGPoint(x: 65.5, y: 65.5),
        CGPoint(x: 67.5, y: 49.5),
        CGPoint(x: 75.5, y: 33.5),
        CGPoint(x: 97.5, y: 75.5),
    ])
}
