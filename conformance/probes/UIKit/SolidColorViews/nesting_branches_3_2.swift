// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_nesting_branches_3_2(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 5, y: 10, width: 32, height: 80))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 4, y: 29, width: 24, height: 18))
    v3.backgroundColor = .green
    v1.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 42, y: 10, width: 32, height: 80))
    v4.backgroundColor = .yellow
    root.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v5.backgroundColor = .magenta
    v4.addSubview(v5)
    let v6 = UIView(frame: CGRect(x: 4, y: 29, width: 24, height: 18))
    v6.backgroundColor = .cyan
    v4.addSubview(v6)
    let v7 = UIView(frame: CGRect(x: 79, y: 10, width: 32, height: 80))
    v7.backgroundColor = .black
    root.addSubview(v7)
    let v8 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v8.backgroundColor = .red
    v7.addSubview(v8)
    let v9 = UIView(frame: CGRect(x: 4, y: 29, width: 24, height: 18))
    v9.backgroundColor = .blue
    v7.addSubview(v9)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 17.5, y: 23.5),
        CGPoint(x: 17.5, y: 47.5),
        CGPoint(x: 21.5, y: 73.5),
        CGPoint(x: 39.5, y: 5.5),
        CGPoint(x: 55.5, y: 23.5),
        CGPoint(x: 55.5, y: 47.5),
        CGPoint(x: 57.5, y: 73.5),
        CGPoint(x: 91.5, y: 23.5),
        CGPoint(x: 91.5, y: 47.5),
        CGPoint(x: 95.5, y: 73.5),
    ])
}
