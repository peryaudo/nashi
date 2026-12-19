// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_order_transform_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.translatedBy(x: 12, y: 9)
    let v3 = UIView(frame: CGRect(x: 18, y: 32, width: 58, height: 46))
    v3.backgroundColor = .green
    root.addSubview(v3)
    root.bringSubviewToFront(v1)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 15.5, y: 15.5),
        CGPoint(x: 23.5, y: 37.5),
        CGPoint(x: 35.5, y: 37.5),
        CGPoint(x: 45.5, y: 75.5),
        CGPoint(x: 47.5, y: 41.5),
        CGPoint(x: 47.5, y: 67.5),
        CGPoint(x: 59.5, y: 67.5),
        CGPoint(x: 63.5, y: 53.5),
        CGPoint(x: 81.5, y: 29.5),
        CGPoint(x: 81.5, y: 39.5),
        CGPoint(x: 81.5, y: 49.5),
        CGPoint(x: 95.5, y: 75.5),
    ])
}
