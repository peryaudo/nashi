// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_288(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 33, y: 27, width: 60, height: 48))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 12, y: 10, width: 32, height: 28))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.translatedBy(x: 12, y: 9)
    let v3 = UIView(frame: CGRect(x: 21, y: 34, width: 58, height: 46))
    v3.backgroundColor = .green
    root.addSubview(v3)
    root.bringSubviewToFront(v1)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 27.5, y: 39.5),
        CGPoint(x: 39.5, y: 39.5),
        CGPoint(x: 47.5, y: 77.5),
        CGPoint(x: 49.5, y: 69.5),
        CGPoint(x: 51.5, y: 43.5),
        CGPoint(x: 61.5, y: 69.5),
        CGPoint(x: 67.5, y: 55.5),
        CGPoint(x: 83.5, y: 31.5),
        CGPoint(x: 83.5, y: 41.5),
        CGPoint(x: 83.5, y: 51.5),
        CGPoint(x: 99.5, y: 41.5),
        CGPoint(x: 109.5, y: 17.5),
    ])
}
