// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_offset_half_pixel_method(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    let scale = UIScreen.main.scale
    r.record("scale", Double(scale))
    let pixels: [CGFloat] = [0.49, 0.5, 0.51, 1.49, 1.5, 1.51, -0.49, -0.5, -0.51, -1.49, -1.5, -1.51]
    for (index, pixel) in pixels.enumerated() {
        let point = CGPoint(x: pixel / scale, y: -pixel / scale)
        v.setContentOffset(point, animated: false)
        r.record("input" + String(index), [point.x, point.y].map { String(Double($0).bitPattern) })
        r.record("offset" + String(index), [v.contentOffset.x, v.contentOffset.y].map { String(Double($0).bitPattern) })
        r.record("bounds" + String(index), [v.bounds.origin.x, v.bounds.origin.y].map { String(Double($0).bitPattern) })
    }
}
