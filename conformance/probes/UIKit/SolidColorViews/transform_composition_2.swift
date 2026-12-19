// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_composition_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 35, y: 30, width: 44, height: 32))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 4, width: 16, height: 12))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75).translatedBy(x: 12, y: 9)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 43.5, y: 37.5),
        CGPoint(x: 51.5, y: 57.5),
        CGPoint(x: 59.5, y: 47.5),
        CGPoint(x: 61.5, y: 35.5),
        CGPoint(x: 89.5, y: 55.5),
        CGPoint(x: 95.5, y: 19.5),
    ])
}
