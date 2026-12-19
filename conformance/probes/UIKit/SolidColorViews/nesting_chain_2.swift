// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_nesting_chain_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 7, y: 5, width: 106, height: 90))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 7, y: 5, width: 94, height: 80))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 3.5, y: 3.5),
        CGPoint(x: 11.5, y: 91.5),
        CGPoint(x: 53.5, y: 49.5),
    ])
}
