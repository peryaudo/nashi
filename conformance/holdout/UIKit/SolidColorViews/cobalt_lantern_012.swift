// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_012(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 8, y: 12, width: 32, height: 80))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 45, y: 12, width: 32, height: 80))
    v3.backgroundColor = .green
    root.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 4, y: 5, width: 24, height: 18))
    v4.backgroundColor = .yellow
    v3.addSubview(v4)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 21.5, y: 25.5),
        CGPoint(x: 23.5, y: 51.5),
        CGPoint(x: 57.5, y: 25.5),
        CGPoint(x: 61.5, y: 51.5),
        CGPoint(x: 101.5, y: 25.5),
    ])
}
