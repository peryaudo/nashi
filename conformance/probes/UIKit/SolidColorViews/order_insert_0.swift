// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_order_insert_0(_ r: Recorder) {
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
    let v4 = UIView(frame: CGRect(x: 21, y: 36, width: 64, height: 48))
    v4.backgroundColor = .yellow
    root.addSubview(v4)
    root.insertSubview(v4, at: 0)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 13.5, y: 17.5),
        CGPoint(x: 23.5, y: 69.5),
        CGPoint(x: 25.5, y: 79.5),
        CGPoint(x: 27.5, y: 25.5),
        CGPoint(x: 27.5, y: 43.5),
        CGPoint(x: 37.5, y: 77.5),
        CGPoint(x: 39.5, y: 31.5),
        CGPoint(x: 49.5, y: 51.5),
        CGPoint(x: 69.5, y: 21.5),
        CGPoint(x: 71.5, y: 31.5),
        CGPoint(x: 71.5, y: 67.5),
        CGPoint(x: 85.5, y: 31.5),
        CGPoint(x: 103.5, y: 15.5),
    ])
}
