// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_Snapshot_sample_offset_bounds(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 46))
    root.backgroundColor = UIColor(red: 0.8, green: 0.4, blue: 0.2, alpha: 0.5)
    root.bounds.origin = CGPoint(x: 11, y: 13)

    let child = UIView(frame: CGRect(x: 36, y: 20, width: 18, height: 14))
    child.backgroundColor = .green
    root.addSubview(child)

    r.samples("rgba", root, size: CGSize(width: 72, height: 54), points: [
        CGPoint(x: 30, y: 12),
        CGPoint(x: 48, y: 26),
        CGPoint(x: 30, y: 40),
        CGPoint(x: 8, y: 8),
        CGPoint(x: 62, y: 47)
    ])
}
