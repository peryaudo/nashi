// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_translucent_three_1(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    root.backgroundColor = nil
    let v1 = UIView(frame: CGRect(x: 12, y: 12, width: 64, height: 54))
    v1.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.25)
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 42, y: 18, width: 64, height: 54))
    v2.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 0.5)
    root.addSubview(v2)
    let v3 = UIView(frame: CGRect(x: 30, y: 40, width: 60, height: 50))
    v3.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 0.75)
    root.addSubview(v3)
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 15.5, y: 81.5),
        CGPoint(x: 25.5, y: 25.5),
        CGPoint(x: 35.5, y: 45.5),
        CGPoint(x: 39.5, y: 81.5),
        CGPoint(x: 53.5, y: 29.5),
        CGPoint(x: 55.5, y: 53.5),
        CGPoint(x: 83.5, y: 47.5),
        CGPoint(x: 93.5, y: 29.5),
    ])
}
