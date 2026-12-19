// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_alpha_root_0(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    root.backgroundColor = .red
    root.alpha = 0.25
    let v1 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v1.backgroundColor = .blue
    root.addSubview(v1)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 25.5, y: 23.5),
        CGPoint(x: 79.5, y: 57.5),
    ])
}
