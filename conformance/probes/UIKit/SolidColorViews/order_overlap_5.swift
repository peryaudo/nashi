// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_order_overlap_5(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 8, y: 12, width: 58, height: 55))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 21, y: 19, width: 58, height: 55))
    v2.backgroundColor = .blue
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 34, y: 26, width: 58, height: 55))
    v3.backgroundColor = .green
    root.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 47, y: 33, width: 58, height: 55))
    v4.backgroundColor = .yellow
    root.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 60, y: 40, width: 58, height: 55))
    v5.backgroundColor = .magenta
    root.addSubview(v5)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 13.5, y: 17.5),
        CGPoint(x: 27.5, y: 25.5),
        CGPoint(x: 39.5, y: 31.5),
        CGPoint(x: 51.5, y: 77.5),
        CGPoint(x: 53.5, y: 39.5),
        CGPoint(x: 63.5, y: 43.5),
        CGPoint(x: 69.5, y: 21.5),
        CGPoint(x: 69.5, y: 29.5),
        CGPoint(x: 69.5, y: 35.5),
        CGPoint(x: 71.5, y: 67.5),
        CGPoint(x: 83.5, y: 29.5),
        CGPoint(x: 85.5, y: 47.5),
        CGPoint(x: 95.5, y: 35.5),
        CGPoint(x: 97.5, y: 81.5),
        CGPoint(x: 103.5, y: 15.5),
        CGPoint(x: 111.5, y: 47.5),
    ])
}
