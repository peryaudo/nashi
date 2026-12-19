// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cedar_finch_meadow(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 172, height: 164))
    root.backgroundColor = .green
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 52, y: 47, width: 60, height: 0))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 32
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 172, height: 164)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 56.5, y: 51.5),
        CGPoint(x: 56.5, y: 42.5),
        CGPoint(x: 107.5, y: 51.5),
        CGPoint(x: 107.5, y: 42.5),
        CGPoint(x: 82.5, y: 59.5),
        CGPoint(x: 39.5, y: 55.5),
        CGPoint(x: 157.5, y: 149.5),
    ])
}
