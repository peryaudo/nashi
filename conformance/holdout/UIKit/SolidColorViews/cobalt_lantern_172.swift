// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_172(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 27, y: 20, width: 70, height: 60))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 14, y: 14, width: 40, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 4, y: 4, width: 14, height: 12))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    v2.transform = CGAffineTransform.identity.scaledBy(x: 1.5, y: 0.75)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 37.5, y: 53.5),
        CGPoint(x: 49.5, y: 45.5),
        CGPoint(x: 73.5, y: 45.5),
        CGPoint(x: 87.5, y: 69.5),
        CGPoint(x: 111.5, y: 89.5),
    ])
}
