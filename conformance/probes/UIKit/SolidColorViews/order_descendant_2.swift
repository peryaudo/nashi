// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_order_descendant_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 12, y: 12, width: 68, height: 68))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 8, y: 6, width: 48, height: 44))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 38, y: 30, width: 64, height: 54))
    v3.backgroundColor = .yellow
    root.addSubview(v3)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 21.5, y: 71.5),
        CGPoint(x: 29.5, y: 27.5),
        CGPoint(x: 47.5, y: 71.5),
        CGPoint(x: 53.5, y: 45.5),
        CGPoint(x: 91.5, y: 41.5),
        CGPoint(x: 103.5, y: 15.5),
    ])
}
