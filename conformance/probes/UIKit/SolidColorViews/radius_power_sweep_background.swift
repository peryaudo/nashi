// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_radius_power_sweep_background(_ r: Recorder) {
    for exponent in 27...40 {
        let root = UIView(frame: CGRect(x: 0, y: 0, width: 160, height: 150))
        root.backgroundColor = .white
        root.tintColor = .black
        let v1 = UIView(frame: CGRect(x: 52, y: 42, width: 40, height: 40))
        v1.backgroundColor = .red
        root.addSubview(v1)
        v1.layer.cornerRadius = CGFloat(UInt64(1) << exponent)
        r.record("stored_\(exponent)", Double(v1.layer.cornerRadius))
        let size = CGSize(width: 160, height: 150)
        r.snapshot("tree_\(exponent)", root, size: size)
        r.samples("rgba_\(exponent)", root, size: size, points: [
            CGPoint(x: 60.5, y: 50.5),
            CGPoint(x: 72.5, y: 62.5),
            CGPoint(x: 83.5, y: 73.5),
            CGPoint(x: 36.5, y: 62.5),
            CGPoint(x: 36.5, y: 26.5),
            CGPoint(x: 107.5, y: 62.5),
            CGPoint(x: 107.5, y: 97.5),
            CGPoint(x: 145.5, y: 135.5),
        ])
    }
}
