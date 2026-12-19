// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_056(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 15, y: 14, width: 68, height: 68))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 8, y: 6, width: 48, height: 44))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 8, y: 6, width: 48, height: 44))
    v3.backgroundColor = .green
    v2.addSubview(v3)
    let v4 = UIView(frame: CGRect(x: 41, y: 32, width: 64, height: 54))
    v4.backgroundColor = .yellow
    root.addSubview(v4)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 23.5, y: 73.5),
        CGPoint(x: 27.5, y: 25.5),
        CGPoint(x: 35.5, y: 31.5),
        CGPoint(x: 47.5, y: 75.5),
        CGPoint(x: 55.5, y: 47.5),
        CGPoint(x: 73.5, y: 29.5),
        CGPoint(x: 75.5, y: 35.5),
        CGPoint(x: 93.5, y: 43.5),
        CGPoint(x: 111.5, y: 17.5),
    ])
}
