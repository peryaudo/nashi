// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_072(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = nil
    root.addSubview(v1)
    v1.alpha = 0.25
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 22, y: 17, width: 32, height: 28))
    v3.backgroundColor = .green
    v1.addSubview(v3)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 49.5, y: 41.5),
        CGPoint(x: 65.5, y: 53.5),
        CGPoint(x: 81.5, y: 65.5),
        CGPoint(x: 85.5, y: 35.5),
        CGPoint(x: 109.5, y: 83.5),
    ])
}
