// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_nested_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 27, y: 20, width: 60, height: 52))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 4, width: 38, height: 44))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    v2.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 2.5, y: 97.5),
        CGPoint(x: 95.5, y: 33.5),
        CGPoint(x: 20.5, y: 31.5),
        CGPoint(x: 7.5, y: 37.5),
        CGPoint(x: 82.5, y: 40.5),
        CGPoint(x: 30.5, y: 45.5),
    ])
}
