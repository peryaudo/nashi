// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_order_reparent_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 8, y: 12, width: 58, height: 55))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 21, y: 19, width: 58, height: 55))
    v2.backgroundColor = .blue
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 22, y: 12, width: 42, height: 30))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    v1.addSubview(v3)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 13.5, y: 17.5),
        CGPoint(x: 27.5, y: 59.5),
        CGPoint(x: 45.5, y: 39.5),
        CGPoint(x: 69.5, y: 27.5),
        CGPoint(x: 71.5, y: 67.5),
        CGPoint(x: 99.5, y: 21.5),
    ])
}
