// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_cobalt_lantern_168(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 128, height: 106))
    root.backgroundColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1)
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 38, y: 32, width: 44, height: 32))
    v1.backgroundColor = .red
    root.addSubview(v1)
    let v2 = UIView(frame: CGRect(x: 4, y: 4, width: 16, height: 12))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.transform = CGAffineTransform.identity.rotated(by: 30 * .pi / 180).scaledBy(x: 1.5, y: 0.75).translatedBy(x: 12, y: 9)
    let size = CGSize(width: 128, height: 106)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 51.5, y: 57.5),
        CGPoint(x: 55.5, y: 45.5),
        CGPoint(x: 61.5, y: 51.5),
        CGPoint(x: 71.5, y: 39.5),
        CGPoint(x: 83.5, y: 73.5),
        CGPoint(x: 103.5, y: 23.5),
    ])
}
