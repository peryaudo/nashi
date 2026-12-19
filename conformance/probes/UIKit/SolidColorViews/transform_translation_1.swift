// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_transform_translation_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 35, y: 30, width: 44, height: 32))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 4, width: 16, height: 12))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.translatedBy(x: -12, y: 9)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 29.5, y: 63.5),
        CGPoint(x: 31.5, y: 47.5),
        CGPoint(x: 39.5, y: 49.5),
        CGPoint(x: 45.5, y: 41.5),
        CGPoint(x: 57.5, y: 53.5),
        CGPoint(x: 71.5, y: 35.5),
        CGPoint(x: 97.5, y: 75.5),
    ])
}
