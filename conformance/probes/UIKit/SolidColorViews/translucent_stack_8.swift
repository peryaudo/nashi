// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_translucent_stack_8(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v3.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 0.5)
    root.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v4.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v4)
    let v5 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v5.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v5)
    let v6 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v6.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 0.5)
    root.addSubview(v6)
    let v7 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v7.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    root.addSubview(v7)
    let v8 = UIView(frame: CGRect(x: 30, y: 25, width: 60, height: 48))
    v8.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v8)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 53.5, y: 49.5),
        CGPoint(x: 103.5, y: 83.5),
    ])
}
