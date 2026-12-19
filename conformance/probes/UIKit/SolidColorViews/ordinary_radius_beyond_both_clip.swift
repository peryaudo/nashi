// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_beyond_both_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 79, y: 65, width: 43, height: 57))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 93.25
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 115, height: 129))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 50.5, y: 36.5),
        CGPoint(x: 50.5, y: 92.5),
        CGPoint(x: 50.5, y: 96.5),
        CGPoint(x: 50.5, y: 148.5),
        CGPoint(x: 58.5, y: 44.5),
        CGPoint(x: 58.5, y: 140.5),
        CGPoint(x: 62.5, y: 68.5),
        CGPoint(x: 62.5, y: 92.5),
        CGPoint(x: 62.5, y: 96.5),
        CGPoint(x: 74.5, y: 72.5),
        CGPoint(x: 74.5, y: 116.5),
        CGPoint(x: 82.5, y: 68.5),
        CGPoint(x: 82.5, y: 116.5),
        CGPoint(x: 82.5, y: 124.5),
        CGPoint(x: 86.5, y: 76.5),
        CGPoint(x: 86.5, y: 92.5),
        CGPoint(x: 86.5, y: 96.5),
        CGPoint(x: 86.5, y: 108.5),
        CGPoint(x: 94.5, y: 88.5),
        CGPoint(x: 94.5, y: 100.5),
        CGPoint(x: 98.5, y: 36.5),
        CGPoint(x: 98.5, y: 48.5),
        CGPoint(x: 98.5, y: 72.5),
        CGPoint(x: 98.5, y: 112.5),
        CGPoint(x: 98.5, y: 136.5),
        CGPoint(x: 98.5, y: 148.5),
        CGPoint(x: 102.5, y: 36.5),
        CGPoint(x: 102.5, y: 48.5),
        CGPoint(x: 102.5, y: 72.5),
        CGPoint(x: 102.5, y: 112.5),
        CGPoint(x: 102.5, y: 136.5),
        CGPoint(x: 102.5, y: 148.5),
        CGPoint(x: 106.5, y: 88.5),
        CGPoint(x: 106.5, y: 100.5),
        CGPoint(x: 114.5, y: 76.5),
        CGPoint(x: 114.5, y: 92.5),
        CGPoint(x: 114.5, y: 96.5),
        CGPoint(x: 114.5, y: 108.5),
        CGPoint(x: 118.5, y: 68.5),
        CGPoint(x: 118.5, y: 116.5),
        CGPoint(x: 118.5, y: 124.5),
        CGPoint(x: 126.5, y: 72.5),
        CGPoint(x: 126.5, y: 116.5),
        CGPoint(x: 138.5, y: 68.5),
        CGPoint(x: 138.5, y: 92.5),
        CGPoint(x: 138.5, y: 96.5),
        CGPoint(x: 142.5, y: 44.5),
        CGPoint(x: 142.5, y: 140.5),
        CGPoint(x: 150.5, y: 36.5),
        CGPoint(x: 150.5, y: 92.5),
        CGPoint(x: 150.5, y: 96.5),
        CGPoint(x: 150.5, y: 148.5),
        CGPoint(x: 71.5, y: 68.5),
        CGPoint(x: 86.5, y: 53.5),
        CGPoint(x: 114.5, y: 133.5),
        CGPoint(x: 129.5, y: 118.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
