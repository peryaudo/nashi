// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_nesting_branches_2_3(_ r: Recorder) {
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
    let v4 = UIView(frame: CGRect(x: 4, y: 53, width: 24, height: 18))
    v4.backgroundColor = .yellow
    v1.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 42, y: 10, width: 32, height: 80))
    v5.backgroundColor = .magenta
    root.addSubview(v5)
    let v6 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v6.backgroundColor = .cyan
    v5.addSubview(v6)
    let v7 = UIView(frame: CGRect(x: 4, y: 29, width: 24, height: 18))
    v7.backgroundColor = .black
    v5.addSubview(v7)
    let v8 = UIView(frame: CGRect(x: 4, y: 53, width: 24, height: 18))
    v8.backgroundColor = .red
    v5.addSubview(v8)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 9.5, y: 85.5),
        CGPoint(x: 17.5, y: 23.5),
        CGPoint(x: 17.5, y: 47.5),
        CGPoint(x: 17.5, y: 71.5),
        CGPoint(x: 47.5, y: 85.5),
        CGPoint(x: 55.5, y: 23.5),
        CGPoint(x: 55.5, y: 47.5),
        CGPoint(x: 55.5, y: 71.5),
        CGPoint(x: 97.5, y: 23.5),
    ])
}
