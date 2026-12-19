// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_nesting_branches_3_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 5, y: 10, width: 32, height: 80))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 42, y: 10, width: 32, height: 80))
    v3.backgroundColor = .green
    root.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v4.backgroundColor = .yellow
    v3.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 79, y: 10, width: 32, height: 80))
    v5.backgroundColor = .magenta
    root.addSubview(v5)
    let v6 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v6.backgroundColor = .cyan
    v5.addSubview(v6)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 23.5),
        CGPoint(x: 21.5, y: 49.5),
        CGPoint(x: 39.5, y: 5.5),
        CGPoint(x: 55.5, y: 23.5),
        CGPoint(x: 57.5, y: 49.5),
        CGPoint(x: 91.5, y: 23.5),
        CGPoint(x: 95.5, y: 49.5),
    ])
}
