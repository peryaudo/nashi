// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_092(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    root.backgroundColor = .red
    root.alpha = 0.75
    let v1 = UIView(frame: CGRect(x: 15, y: 12, width: 32, height: 28))
    v1.backgroundColor = .blue
    root.addSubview(v1)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 29.5, y: 25.5),
        CGPoint(x: 85.5, y: 59.5),
    ])
}
