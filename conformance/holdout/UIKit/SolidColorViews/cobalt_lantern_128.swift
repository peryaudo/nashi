// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_128(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v3.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 0.5)
    root.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v4.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v4)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 57.5, y: 51.5),
        CGPoint(x: 109.5, y: 83.5),
    ])
}
