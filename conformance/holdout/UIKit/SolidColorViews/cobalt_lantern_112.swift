// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_112(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 23, y: 20, width: 60, height: 48))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 45, y: 35, width: 60, height: 48))
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v2)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 19.5, y: 87.5),
        CGPoint(x: 33.5, y: 31.5),
        CGPoint(x: 61.5, y: 51.5),
        CGPoint(x: 93.5, y: 71.5),
    ])
}
