// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_translucent_overlap_4(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 20, y: 18, width: 60, height: 48))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.75)
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 42, y: 33, width: 60, height: 48))
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.25)
    root.addSubview(v2)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 83.5),
        CGPoint(x: 31.5, y: 29.5),
        CGPoint(x: 59.5, y: 49.5),
        CGPoint(x: 91.5, y: 43.5),
    ])
}
