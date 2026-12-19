// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_Snapshot_sample_translucent_child(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 18))
    root.backgroundColor = .red

    let child = UIView(frame: CGRect(x: 30, y: 7, width: 20, height: 14))
    child.backgroundColor = .blue
    child.alpha = 0.5
    root.addSubview(child)

    r.samples("rgba", root, size: CGSize(width: 64, height: 48), points: [
        CGPoint(x: 36, y: 12),
        CGPoint(x: 36, y: 35),
        CGPoint(x: 8, y: 12),
        CGPoint(x: 44, y: 16),
        CGPoint(x: 57, y: 40)
    ])
}
