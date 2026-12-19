// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_116(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 15, y: 14, width: 64, height: 54))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.25)
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 45, y: 20, width: 64, height: 54))
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 33, y: 42, width: 60, height: 50))
    v3.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 0.75)
    root.addSubview(v3)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 29.5, y: 27.5),
        CGPoint(x: 39.5, y: 47.5),
        CGPoint(x: 41.5, y: 83.5),
        CGPoint(x: 55.5, y: 31.5),
        CGPoint(x: 57.5, y: 55.5),
        CGPoint(x: 85.5, y: 49.5),
        CGPoint(x: 97.5, y: 31.5),
        CGPoint(x: 111.5, y: 89.5),
    ])
}
