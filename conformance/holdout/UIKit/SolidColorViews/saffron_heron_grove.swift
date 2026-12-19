// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_saffron_heron_grove(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 176, height: 160))
    root.backgroundColor = .green
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 56, y: 46, width: 48, height: 36))
    v1.backgroundColor = .red
    root.addSubview(v1)
    // Halfway between Float's greatest finite value and 2^128.
    let overflowMidpoint: CGFloat = 0x1.ffffffp127
    v1.layer.cornerRadius = overflowMidpoint.nextDown
    r.record("stored", Double(v1.layer.cornerRadius))
    let size = CGSize(width: 176, height: 160)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 64.5, y: 54.5),
        CGPoint(x: 80.5, y: 64.5),
        CGPoint(x: 95.5, y: 74.5),
        CGPoint(x: 40.5, y: 64.5),
        CGPoint(x: 40.5, y: 30.5),
        CGPoint(x: 119.5, y: 64.5),
        CGPoint(x: 119.5, y: 97.5),
        CGPoint(x: 161.5, y: 145.5),
    ])
}
