// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_ordinary_radius_large_square_clip(_ r: Recorder) {
    let size = CGSize(width: 240, height: 220)
    let root = UIView(frame: CGRect(origin: .zero, size: size))
    root.backgroundColor = .white
    root.tintColor = .black
    let parent = UIView(frame: CGRect(x: 65, y: 51, width: 78, height: 78))
    parent.backgroundColor = .red
    root.addSubview(parent)
    parent.layer.cornerRadius = 117.5
    let child = UIView(frame: CGRect(x: -36, y: -36, width: 150, height: 150))
    child.backgroundColor = .blue
    parent.addSubview(child)
    parent.layer.masksToBounds = true
    r.record("stored", Double(parent.layer.cornerRadius))
    r.record("clip_1", [parent.clipsToBounds, parent.layer.masksToBounds])
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 36.5, y: 22.5),
        CGPoint(x: 36.5, y: 82.5),
        CGPoint(x: 36.5, y: 90.5),
        CGPoint(x: 36.5, y: 102.5),
        CGPoint(x: 36.5, y: 158.5),
        CGPoint(x: 44.5, y: 30.5),
        CGPoint(x: 44.5, y: 74.5),
        CGPoint(x: 44.5, y: 150.5),
        CGPoint(x: 60.5, y: 126.5),
        CGPoint(x: 68.5, y: 54.5),
        CGPoint(x: 68.5, y: 66.5),
        CGPoint(x: 68.5, y: 114.5),
        CGPoint(x: 68.5, y: 126.5),
        CGPoint(x: 76.5, y: 86.5),
        CGPoint(x: 76.5, y: 90.5),
        CGPoint(x: 76.5, y: 126.5),
        CGPoint(x: 80.5, y: 54.5),
        CGPoint(x: 84.5, y: 70.5),
        CGPoint(x: 88.5, y: 30.5),
        CGPoint(x: 88.5, y: 106.5),
        CGPoint(x: 88.5, y: 150.5),
        CGPoint(x: 92.5, y: 78.5),
        CGPoint(x: 96.5, y: 22.5),
        CGPoint(x: 96.5, y: 98.5),
        CGPoint(x: 96.5, y: 158.5),
        CGPoint(x: 100.5, y: 62.5),
        CGPoint(x: 100.5, y: 90.5),
        CGPoint(x: 100.5, y: 118.5),
        CGPoint(x: 104.5, y: 22.5),
        CGPoint(x: 104.5, y: 62.5),
        CGPoint(x: 104.5, y: 86.5),
        CGPoint(x: 104.5, y: 90.5),
        CGPoint(x: 104.5, y: 114.5),
        CGPoint(x: 104.5, y: 158.5),
        CGPoint(x: 112.5, y: 82.5),
        CGPoint(x: 112.5, y: 98.5),
        CGPoint(x: 116.5, y: 22.5),
        CGPoint(x: 116.5, y: 158.5),
        CGPoint(x: 120.5, y: 74.5),
        CGPoint(x: 120.5, y: 106.5),
        CGPoint(x: 124.5, y: 126.5),
        CGPoint(x: 128.5, y: 54.5),
        CGPoint(x: 128.5, y: 90.5),
        CGPoint(x: 132.5, y: 86.5),
        CGPoint(x: 136.5, y: 122.5),
        CGPoint(x: 140.5, y: 46.5),
        CGPoint(x: 140.5, y: 54.5),
        CGPoint(x: 140.5, y: 62.5),
        CGPoint(x: 140.5, y: 110.5),
        CGPoint(x: 164.5, y: 30.5),
        CGPoint(x: 164.5, y: 74.5),
        CGPoint(x: 164.5, y: 150.5),
        CGPoint(x: 172.5, y: 22.5),
        CGPoint(x: 172.5, y: 82.5),
        CGPoint(x: 172.5, y: 90.5),
        CGPoint(x: 172.5, y: 102.5),
        CGPoint(x: 172.5, y: 158.5),
        CGPoint(x: 53.5, y: 58.5),
        CGPoint(x: 72.5, y: 39.5),
        CGPoint(x: 135.5, y: 140.5),
        CGPoint(x: 154.5, y: 121.5),
        CGPoint(x: 12.5, y: 11.5),
    ])
}
