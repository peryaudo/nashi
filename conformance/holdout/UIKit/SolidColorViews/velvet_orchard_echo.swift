// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_velvet_orchard_echo(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 132, height: 112))
    root.backgroundColor = .green
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 32, y: 24, width: 48, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = .nan
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 132, height: 112)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 56.5, y: 48.5),
        CGPoint(x: 34.5, y: 26.5),
        CGPoint(x: 35.5, y: 48.5),
        CGPoint(x: 26.5, y: 48.5),
        CGPoint(x: 112.5, y: 92.5),
    ])
}
