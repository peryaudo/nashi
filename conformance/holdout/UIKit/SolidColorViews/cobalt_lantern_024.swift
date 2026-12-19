// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_024(_ r: Recorder) {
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
    v2.bounds.origin = CGPoint(x: 9, y: 0)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 13.5, y: 11.5),
        CGPoint(x: 51.5, y: 51.5),
        CGPoint(x: 103.5, y: 19.5),
        CGPoint(x: 121.5, y: 99.5),
    ])
}
