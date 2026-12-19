// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_square_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 72, y: 58, width: 54, height: 54))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 52.5
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 126, height: 126))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 43.5, y: 29.5),
        CGPoint(x: 43.5, y: 81.5),
        CGPoint(x: 43.5, y: 85.5),
        CGPoint(x: 43.5, y: 141.5),
        CGPoint(x: 51.5, y: 37.5),
        CGPoint(x: 51.5, y: 93.5),
        CGPoint(x: 51.5, y: 133.5),
        CGPoint(x: 55.5, y: 77.5),
        CGPoint(x: 75.5, y: 61.5),
        CGPoint(x: 75.5, y: 85.5),
        CGPoint(x: 75.5, y: 105.5),
        CGPoint(x: 83.5, y: 69.5),
        CGPoint(x: 83.5, y: 101.5),
        CGPoint(x: 87.5, y: 129.5),
        CGPoint(x: 91.5, y: 41.5),
        CGPoint(x: 95.5, y: 29.5),
        CGPoint(x: 95.5, y: 81.5),
        CGPoint(x: 95.5, y: 85.5),
        CGPoint(x: 95.5, y: 97.5),
        CGPoint(x: 95.5, y: 137.5),
        CGPoint(x: 99.5, y: 29.5),
        CGPoint(x: 99.5, y: 61.5),
        CGPoint(x: 99.5, y: 81.5),
        CGPoint(x: 99.5, y: 85.5),
        CGPoint(x: 99.5, y: 97.5),
        CGPoint(x: 99.5, y: 141.5),
        CGPoint(x: 107.5, y: 37.5),
        CGPoint(x: 107.5, y: 133.5),
        CGPoint(x: 111.5, y: 81.5),
        CGPoint(x: 111.5, y: 101.5),
        CGPoint(x: 115.5, y: 69.5),
        CGPoint(x: 119.5, y: 61.5),
        CGPoint(x: 119.5, y: 93.5),
        CGPoint(x: 143.5, y: 73.5),
        CGPoint(x: 147.5, y: 37.5),
        CGPoint(x: 147.5, y: 93.5),
        CGPoint(x: 147.5, y: 133.5),
        CGPoint(x: 151.5, y: 81.5),
        CGPoint(x: 155.5, y: 29.5),
        CGPoint(x: 155.5, y: 85.5),
        CGPoint(x: 155.5, y: 141.5),
        CGPoint(x: 56.5, y: 61.5),
        CGPoint(x: 60.5, y: 65.5),
        CGPoint(x: 64.5, y: 61.5),
        CGPoint(x: 75.5, y: 42.5),
        CGPoint(x: 75.5, y: 50.5),
        CGPoint(x: 79.5, y: 46.5),
        CGPoint(x: 118.5, y: 123.5),
        CGPoint(x: 122.5, y: 119.5),
        CGPoint(x: 122.5, y: 127.5),
        CGPoint(x: 133.5, y: 108.5),
        CGPoint(x: 137.5, y: 104.5),
        CGPoint(x: 141.5, y: 108.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
