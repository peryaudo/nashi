// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_nested_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 27, y: 20, width: 60, height: 52))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 4, width: 38, height: 44))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    v2.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 117.5, y: 97.5),
        CGPoint(x: 70.5, y: 64.5),
        CGPoint(x: 55.5, y: 65.5),
        CGPoint(x: 74.5, y: 46.5),
        CGPoint(x: 50.5, y: 42.5),
    ])
}
