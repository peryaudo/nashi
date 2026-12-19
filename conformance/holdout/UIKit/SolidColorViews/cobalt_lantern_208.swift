// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_208(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 11, y: 9, width: 90, height: 80))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 12
    let v2 = UIView(frame: CGRect(x: 8, y: 7, width: 75, height: 65))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v2.layer.cornerRadius = 12
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 15.5, y: 17.5),
        CGPoint(x: 51.5, y: 47.5),
        CGPoint(x: 113.5, y: 91.5),
    ])
}
