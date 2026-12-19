// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SolidColorViews_large_radius_tall_100_clip(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 100))
    root.backgroundColor = .white
    root.tintColor = .black
    let v1 = UIView(frame: CGRect(x: 26, y: 20, width: 36, height: 60))
    v1.backgroundColor = .red
    root.addSubview(v1)
    v1.layer.cornerRadius = 100
    let v2 = UIView(frame: CGRect(x: -8, y: -8, width: 52, height: 76))
    v2.backgroundColor = .blue
    v1.addSubview(v2)
    v1.clipsToBounds = true
    r.record("clip_1", [v1.clipsToBounds, v1.layer.masksToBounds])
    let size = CGSize(width: 120, height: 100)
    r.snapshot("tree", root, size: size)
    r.samples("rgba", root, size: size, points: [
        CGPoint(x: 28.5, y: 22.5),
        CGPoint(x: 43.5, y: 22.5),
        CGPoint(x: 48.5, y: 22.5),
        CGPoint(x: 58.5, y: 22.5),
        CGPoint(x: 33.5, y: 27.5),
        CGPoint(x: 43.5, y: 27.5),
        CGPoint(x: 53.5, y: 27.5),
        CGPoint(x: 33.5, y: 32.5),
        CGPoint(x: 38.5, y: 32.5),
        CGPoint(x: 43.5, y: 32.5),
        CGPoint(x: 53.5, y: 32.5),
        CGPoint(x: 58.5, y: 32.5),
        CGPoint(x: 28.5, y: 37.5),
        CGPoint(x: 33.5, y: 37.5),
        CGPoint(x: 38.5, y: 37.5),
        CGPoint(x: 48.5, y: 37.5),
        CGPoint(x: 53.5, y: 37.5),
        CGPoint(x: 58.5, y: 37.5),
        CGPoint(x: 28.5, y: 42.5),
        CGPoint(x: 33.5, y: 42.5),
        CGPoint(x: 43.5, y: 42.5),
        CGPoint(x: 53.5, y: 42.5),
        CGPoint(x: 58.5, y: 42.5),
        CGPoint(x: 38.5, y: 47.5),
        CGPoint(x: 43.5, y: 47.5),
        CGPoint(x: 48.5, y: 47.5),
        CGPoint(x: 38.5, y: 52.5),
        CGPoint(x: 43.5, y: 52.5),
        CGPoint(x: 48.5, y: 52.5),
        CGPoint(x: 28.5, y: 57.5),
        CGPoint(x: 33.5, y: 57.5),
        CGPoint(x: 43.5, y: 57.5),
        CGPoint(x: 53.5, y: 57.5),
        CGPoint(x: 58.5, y: 57.5),
        CGPoint(x: 28.5, y: 62.5),
        CGPoint(x: 33.5, y: 62.5),
        CGPoint(x: 38.5, y: 62.5),
        CGPoint(x: 48.5, y: 62.5),
        CGPoint(x: 53.5, y: 62.5),
        CGPoint(x: 58.5, y: 62.5),
        CGPoint(x: 33.5, y: 67.5),
        CGPoint(x: 38.5, y: 67.5),
        CGPoint(x: 43.5, y: 67.5),
        CGPoint(x: 53.5, y: 67.5),
        CGPoint(x: 58.5, y: 67.5),
        CGPoint(x: 33.5, y: 72.5),
        CGPoint(x: 43.5, y: 72.5),
        CGPoint(x: 53.5, y: 72.5),
        CGPoint(x: 28.5, y: 77.5),
        CGPoint(x: 43.5, y: 77.5),
        CGPoint(x: 48.5, y: 77.5),
        CGPoint(x: 58.5, y: 77.5),
        CGPoint(x: 44.5, y: 50.5),
        CGPoint(x: 12.5, y: 10.5),
        CGPoint(x: 23.5, y: 50.5),
        CGPoint(x: 33.5, y: 22.5),
        CGPoint(x: 38.5, y: 22.5),
        CGPoint(x: 28.5, y: 27.5),
        CGPoint(x: 58.5, y: 27.5),
        CGPoint(x: 28.5, y: 32.5),
        CGPoint(x: 28.5, y: 67.5),
        CGPoint(x: 28.5, y: 72.5),
        CGPoint(x: 58.5, y: 72.5),
        CGPoint(x: 33.5, y: 77.5),
        CGPoint(x: 38.5, y: 77.5),
        CGPoint(x: 34.5, y: 36.5),
        CGPoint(x: 43.5, y: 25.5),
        CGPoint(x: 44.5, y: 25.5),
        CGPoint(x: 53.5, y: 36.5),
        CGPoint(x: 43.5, y: 49.5),
        CGPoint(x: 44.5, y: 49.5),
        CGPoint(x: 43.5, y: 74.5),
        CGPoint(x: 43.5, y: 50.5),
        CGPoint(x: 44.5, y: 74.5),
        CGPoint(x: 34.5, y: 63.5),
        CGPoint(x: 53.5, y: 63.5),
        CGPoint(x: 21.5, y: 15.5),
        CGPoint(x: 29.5, y: 16.5),
        CGPoint(x: 36.5, y: 15.5),
        CGPoint(x: 65.5, y: 15.5),
        CGPoint(x: 21.5, y: 23.5),
        CGPoint(x: 65.5, y: 23.5),
        CGPoint(x: 21.5, y: 44.5),
        CGPoint(x: 66.5, y: 44.5),
        CGPoint(x: 21.5, y: 83.5),
        CGPoint(x: 29.5, y: 83.5),
        CGPoint(x: 37.5, y: 83.5),
        CGPoint(x: 65.5, y: 83.5),
        CGPoint(x: 96.5, y: 50.5),
    ])
}
