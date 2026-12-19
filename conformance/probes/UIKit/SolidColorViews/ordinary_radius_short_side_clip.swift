// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_short_side_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 71, y: 57, width: 74, height: 30))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 19.25
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 146, height: 102))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 42.5, y: 28.5),
        CGPoint(x: 42.5, y: 68.5),
        CGPoint(x: 42.5, y: 72.5),
        CGPoint(x: 42.5, y: 116.5),
        CGPoint(x: 50.5, y: 36.5),
        CGPoint(x: 50.5, y: 108.5),
        CGPoint(x: 54.5, y: 68.5),
        CGPoint(x: 54.5, y: 72.5),
        CGPoint(x: 90.5, y: 68.5),
        CGPoint(x: 90.5, y: 72.5),
        CGPoint(x: 94.5, y: 36.5),
        CGPoint(x: 94.5, y: 108.5),
        CGPoint(x: 102.5, y: 28.5),
        CGPoint(x: 102.5, y: 68.5),
        CGPoint(x: 102.5, y: 72.5),
        CGPoint(x: 102.5, y: 116.5),
        CGPoint(x: 110.5, y: 28.5),
        CGPoint(x: 110.5, y: 68.5),
        CGPoint(x: 110.5, y: 72.5),
        CGPoint(x: 110.5, y: 116.5),
        CGPoint(x: 122.5, y: 28.5),
        CGPoint(x: 122.5, y: 68.5),
        CGPoint(x: 122.5, y: 72.5),
        CGPoint(x: 122.5, y: 112.5),
        CGPoint(x: 142.5, y: 84.5),
        CGPoint(x: 158.5, y: 68.5),
        CGPoint(x: 162.5, y: 72.5),
        CGPoint(x: 166.5, y: 36.5),
        CGPoint(x: 166.5, y: 108.5),
        CGPoint(x: 170.5, y: 68.5),
        CGPoint(x: 174.5, y: 28.5),
        CGPoint(x: 174.5, y: 72.5),
        CGPoint(x: 174.5, y: 116.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
