// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_combined_color_radius_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.25)
    v1.layer.cornerRadius = 12
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 55.5, y: 49.5),
        CGPoint(x: 81.5, y: 63.5),
        CGPoint(x: 103.5, y: 83.5),
        CGPoint(x: 31.5, y: 26.5),
        CGPoint(x: 88.5, y: 71.5),
    ])
}
