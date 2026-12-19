// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_004(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 10, y: 7, width: 106, height: 90))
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
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 13.5, y: 11.5),
        CGPoint(x: 21.5, y: 15.5),
        CGPoint(x: 27.5, y: 21.5),
        CGPoint(x: 35.5, y: 25.5),
        CGPoint(x: 63.5, y: 51.5),
        CGPoint(x: 121.5, y: 99.5),
    ])
}
