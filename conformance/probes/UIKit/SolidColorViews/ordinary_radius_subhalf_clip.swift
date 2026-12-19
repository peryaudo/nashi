// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_subhalf_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 67, y: 61, width: 58, height: 46))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 18.75
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 130, height: 118))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 38.5, y: 32.5),
        CGPoint(x: 38.5, y: 80.5),
        CGPoint(x: 38.5, y: 84.5),
        CGPoint(x: 38.5, y: 136.5),
        CGPoint(x: 46.5, y: 40.5),
        CGPoint(x: 46.5, y: 128.5),
        CGPoint(x: 50.5, y: 80.5),
        CGPoint(x: 50.5, y: 84.5),
        CGPoint(x: 70.5, y: 64.5),
        CGPoint(x: 70.5, y: 104.5),
        CGPoint(x: 82.5, y: 92.5),
        CGPoint(x: 86.5, y: 40.5),
        CGPoint(x: 86.5, y: 80.5),
        CGPoint(x: 86.5, y: 128.5),
        CGPoint(x: 90.5, y: 84.5),
        CGPoint(x: 94.5, y: 32.5),
        CGPoint(x: 94.5, y: 72.5),
        CGPoint(x: 94.5, y: 136.5),
        CGPoint(x: 98.5, y: 32.5),
        CGPoint(x: 98.5, y: 80.5),
        CGPoint(x: 98.5, y: 84.5),
        CGPoint(x: 98.5, y: 136.5),
        CGPoint(x: 106.5, y: 40.5),
        CGPoint(x: 106.5, y: 128.5),
        CGPoint(x: 110.5, y: 80.5),
        CGPoint(x: 110.5, y: 84.5),
        CGPoint(x: 122.5, y: 64.5),
        CGPoint(x: 122.5, y: 104.5),
        CGPoint(x: 138.5, y: 72.5),
        CGPoint(x: 142.5, y: 92.5),
        CGPoint(x: 146.5, y: 40.5),
        CGPoint(x: 146.5, y: 80.5),
        CGPoint(x: 146.5, y: 128.5),
        CGPoint(x: 150.5, y: 84.5),
        CGPoint(x: 154.5, y: 32.5),
        CGPoint(x: 154.5, y: 136.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
