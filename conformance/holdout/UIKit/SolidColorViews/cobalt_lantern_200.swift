// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_200(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 29, y: 22, width: 40, height: 40))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 100
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 30.5, y: 23.5),
        CGPoint(x: 39.5, y: 26.5),
        CGPoint(x: 51.5, y: 39.5),
        CGPoint(x: 65.5, y: 25.5),
        CGPoint(x: 97.5, y: 73.5),
    ])
}
