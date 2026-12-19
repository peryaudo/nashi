// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_tall_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 82, y: 49, width: 34, height: 78))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 51.25
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 106, height: 150))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 53.5, y: 20.5),
        CGPoint(x: 53.5, y: 80.5),
        CGPoint(x: 53.5, y: 88.5),
        CGPoint(x: 53.5, y: 100.5),
        CGPoint(x: 53.5, y: 156.5),
        CGPoint(x: 61.5, y: 28.5),
        CGPoint(x: 61.5, y: 72.5),
        CGPoint(x: 61.5, y: 148.5),
        CGPoint(x: 85.5, y: 100.5),
        CGPoint(x: 89.5, y: 64.5),
        CGPoint(x: 89.5, y: 112.5),
        CGPoint(x: 97.5, y: 20.5),
        CGPoint(x: 97.5, y: 32.5),
        CGPoint(x: 97.5, y: 52.5),
        CGPoint(x: 97.5, y: 72.5),
        CGPoint(x: 97.5, y: 84.5),
        CGPoint(x: 97.5, y: 88.5),
        CGPoint(x: 97.5, y: 100.5),
        CGPoint(x: 97.5, y: 120.5),
        CGPoint(x: 97.5, y: 144.5),
        CGPoint(x: 97.5, y: 156.5),
        CGPoint(x: 101.5, y: 20.5),
        CGPoint(x: 101.5, y: 32.5),
        CGPoint(x: 101.5, y: 52.5),
        CGPoint(x: 101.5, y: 72.5),
        CGPoint(x: 101.5, y: 84.5),
        CGPoint(x: 101.5, y: 88.5),
        CGPoint(x: 101.5, y: 100.5),
        CGPoint(x: 101.5, y: 120.5),
        CGPoint(x: 101.5, y: 144.5),
        CGPoint(x: 101.5, y: 156.5),
        CGPoint(x: 109.5, y: 64.5),
        CGPoint(x: 109.5, y: 112.5),
        CGPoint(x: 113.5, y: 100.5),
        CGPoint(x: 137.5, y: 28.5),
        CGPoint(x: 137.5, y: 72.5),
        CGPoint(x: 137.5, y: 148.5),
        CGPoint(x: 145.5, y: 20.5),
        CGPoint(x: 145.5, y: 80.5),
        CGPoint(x: 145.5, y: 88.5),
        CGPoint(x: 145.5, y: 100.5),
        CGPoint(x: 145.5, y: 156.5),
        CGPoint(x: 66.5, y: 52.5),
        CGPoint(x: 70.5, y: 56.5),
        CGPoint(x: 85.5, y: 33.5),
        CGPoint(x: 85.5, y: 41.5),
        CGPoint(x: 89.5, y: 37.5),
        CGPoint(x: 108.5, y: 138.5),
        CGPoint(x: 112.5, y: 134.5),
        CGPoint(x: 112.5, y: 142.5),
        CGPoint(x: 127.5, y: 119.5),
        CGPoint(x: 131.5, y: 123.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
