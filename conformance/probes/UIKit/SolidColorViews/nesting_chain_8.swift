// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_nesting_chain_8(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 7, y: 5, width: 106, height: 90))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 7, y: 5, width: 94, height: 80))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 7, y: 5, width: 82, height: 70))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 7, y: 5, width: 70, height: 60))
    v4.backgroundColor = .yellow
    v3.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 7, y: 5, width: 58, height: 50))
    v5.backgroundColor = .magenta
    v4.addSubview(v5)
    let v6 = UIView(frame: CGRect(x: 7, y: 5, width: 46, height: 40))
    v6.backgroundColor = .cyan
    v5.addSubview(v6)
    let v7 = UIView(frame: CGRect(x: 7, y: 5, width: 34, height: 30))
    v7.backgroundColor = .black
    v6.addSubview(v7)
    let v8 = UIView(frame: CGRect(x: 7, y: 5, width: 22, height: 20))
    v8.backgroundColor = .red
    v7.addSubview(v8)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 3.5, y: 3.5),
        CGPoint(x: 11.5, y: 91.5),
        CGPoint(x: 17.5, y: 13.5),
        CGPoint(x: 25.5, y: 81.5),
        CGPoint(x: 31.5, y: 23.5),
        CGPoint(x: 39.5, y: 71.5),
        CGPoint(x: 45.5, y: 33.5),
        CGPoint(x: 53.5, y: 61.5),
        CGPoint(x: 65.5, y: 49.5),
    ])
}
