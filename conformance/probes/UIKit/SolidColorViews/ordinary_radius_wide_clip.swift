// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_wide_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 62, y: 67, width: 82, height: 42))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 77.5
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 154, height: 114))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 33.5, y: 38.5),
        CGPoint(x: 33.5, y: 86.5),
        CGPoint(x: 33.5, y: 90.5),
        CGPoint(x: 33.5, y: 138.5),
        CGPoint(x: 41.5, y: 46.5),
        CGPoint(x: 41.5, y: 130.5),
        CGPoint(x: 45.5, y: 86.5),
        CGPoint(x: 45.5, y: 90.5),
        CGPoint(x: 65.5, y: 62.5),
        CGPoint(x: 65.5, y: 70.5),
        CGPoint(x: 65.5, y: 106.5),
        CGPoint(x: 73.5, y: 86.5),
        CGPoint(x: 73.5, y: 90.5),
        CGPoint(x: 77.5, y: 70.5),
        CGPoint(x: 85.5, y: 46.5),
        CGPoint(x: 85.5, y: 78.5),
        CGPoint(x: 85.5, y: 98.5),
        CGPoint(x: 85.5, y: 130.5),
        CGPoint(x: 93.5, y: 38.5),
        CGPoint(x: 93.5, y: 138.5),
        CGPoint(x: 97.5, y: 106.5),
        CGPoint(x: 101.5, y: 70.5),
        CGPoint(x: 101.5, y: 86.5),
        CGPoint(x: 101.5, y: 90.5),
        CGPoint(x: 105.5, y: 38.5),
        CGPoint(x: 105.5, y: 70.5),
        CGPoint(x: 105.5, y: 86.5),
        CGPoint(x: 105.5, y: 90.5),
        CGPoint(x: 105.5, y: 106.5),
        CGPoint(x: 105.5, y: 138.5),
        CGPoint(x: 117.5, y: 38.5),
        CGPoint(x: 117.5, y: 78.5),
        CGPoint(x: 117.5, y: 98.5),
        CGPoint(x: 117.5, y: 138.5),
        CGPoint(x: 133.5, y: 86.5),
        CGPoint(x: 133.5, y: 90.5),
        CGPoint(x: 141.5, y: 62.5),
        CGPoint(x: 141.5, y: 70.5),
        CGPoint(x: 141.5, y: 102.5),
        CGPoint(x: 141.5, y: 114.5),
        CGPoint(x: 157.5, y: 78.5),
        CGPoint(x: 157.5, y: 98.5),
        CGPoint(x: 165.5, y: 46.5),
        CGPoint(x: 165.5, y: 86.5),
        CGPoint(x: 165.5, y: 90.5),
        CGPoint(x: 165.5, y: 130.5),
        CGPoint(x: 173.5, y: 38.5),
        CGPoint(x: 173.5, y: 138.5),
        CGPoint(x: 46.5, y: 70.5),
        CGPoint(x: 50.5, y: 74.5),
        CGPoint(x: 54.5, y: 70.5),
        CGPoint(x: 69.5, y: 55.5),
        CGPoint(x: 136.5, y: 120.5),
        CGPoint(x: 151.5, y: 105.5),
        CGPoint(x: 155.5, y: 101.5),
        CGPoint(x: 159.5, y: 105.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
