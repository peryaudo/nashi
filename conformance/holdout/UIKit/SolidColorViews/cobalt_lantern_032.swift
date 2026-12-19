// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_032(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 11, y: 14, width: 58, height: 55))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 24, y: 21, width: 58, height: 55))
    v2.backgroundColor = .blue
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 37, y: 28, width: 58, height: 55))
    v3.backgroundColor = .green
    root.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 50, y: 35, width: 58, height: 55))
    v4.backgroundColor = .yellow
    root.addSubview(v4)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 21.5),
        CGPoint(x: 31.5, y: 27.5),
        CGPoint(x: 43.5, y: 35.5),
        CGPoint(x: 59.5, y: 45.5),
        CGPoint(x: 71.5, y: 23.5),
        CGPoint(x: 73.5, y: 31.5),
        CGPoint(x: 75.5, y: 41.5),
        CGPoint(x: 85.5, y: 31.5),
        CGPoint(x: 87.5, y: 41.5),
        CGPoint(x: 101.5, y: 41.5),
        CGPoint(x: 109.5, y: 17.5),
    ])
}
