// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_long_side_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 63, y: 54, width: 66, height: 34))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 39.5
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 138, height: 106))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 34.5, y: 25.5),
        CGPoint(x: 34.5, y: 69.5),
        CGPoint(x: 34.5, y: 73.5),
        CGPoint(x: 34.5, y: 117.5),
        CGPoint(x: 42.5, y: 33.5),
        CGPoint(x: 42.5, y: 109.5),
        CGPoint(x: 46.5, y: 69.5),
        CGPoint(x: 46.5, y: 73.5),
        CGPoint(x: 66.5, y: 85.5),
        CGPoint(x: 70.5, y: 61.5),
        CGPoint(x: 74.5, y: 81.5),
        CGPoint(x: 82.5, y: 69.5),
        CGPoint(x: 82.5, y: 73.5),
        CGPoint(x: 86.5, y: 33.5),
        CGPoint(x: 86.5, y: 109.5),
        CGPoint(x: 94.5, y: 25.5),
        CGPoint(x: 94.5, y: 69.5),
        CGPoint(x: 94.5, y: 73.5),
        CGPoint(x: 94.5, y: 117.5),
        CGPoint(x: 98.5, y: 25.5),
        CGPoint(x: 98.5, y: 69.5),
        CGPoint(x: 98.5, y: 73.5),
        CGPoint(x: 98.5, y: 117.5),
        CGPoint(x: 106.5, y: 33.5),
        CGPoint(x: 106.5, y: 109.5),
        CGPoint(x: 110.5, y: 69.5),
        CGPoint(x: 110.5, y: 73.5),
        CGPoint(x: 118.5, y: 61.5),
        CGPoint(x: 118.5, y: 81.5),
        CGPoint(x: 146.5, y: 69.5),
        CGPoint(x: 146.5, y: 73.5),
        CGPoint(x: 150.5, y: 33.5),
        CGPoint(x: 150.5, y: 109.5),
        CGPoint(x: 158.5, y: 25.5),
        CGPoint(x: 158.5, y: 69.5),
        CGPoint(x: 158.5, y: 73.5),
        CGPoint(x: 158.5, y: 117.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
