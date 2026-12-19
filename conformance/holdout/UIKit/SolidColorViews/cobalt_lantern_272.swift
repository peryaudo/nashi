// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_272(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.75)
    v1.layer.cornerRadius = 20
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 59.5, y: 51.5),
        CGPoint(x: 85.5, y: 47.5),
        CGPoint(x: 89.5, y: 71.5),
        CGPoint(x: 109.5, y: 83.5),
    ])
}
