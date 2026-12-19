// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_alpha_group_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = nil
    root.addSubview(v1)
    v1.alpha = 0.25
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 22, y: 17, width: 32, height: 28))
    v3.backgroundColor = .green
    v1.addSubview(v3)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 47.5, y: 41.5),
        CGPoint(x: 61.5, y: 51.5),
        CGPoint(x: 79.5, y: 47.5),
        CGPoint(x: 81.5, y: 33.5),
        CGPoint(x: 103.5, y: 83.5),
    ])
}
