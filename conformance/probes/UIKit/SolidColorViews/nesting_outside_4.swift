// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_nesting_outside_4(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 8, y: 20, width: 18, height: 38))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 22, y: 0, width: 18, height: 38))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 22, y: 0, width: 18, height: 38))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 22, y: 0, width: 18, height: 38))
    v4.backgroundColor = .yellow
    v3.addSubview(v4)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 29.5),
        CGPoint(x: 39.5, y: 29.5),
        CGPoint(x: 61.5, y: 29.5),
        CGPoint(x: 83.5, y: 29.5),
        CGPoint(x: 99.5, y: 77.5),
    ])
}
