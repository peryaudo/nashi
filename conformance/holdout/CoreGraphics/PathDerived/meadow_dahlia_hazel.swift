// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func rect(_ x: CGFloat = 0, _ y: CGFloat = 0, _ w: CGFloat = 100, _ h: CGFloat = 100) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}

private func circle(_ x: CGFloat = 0, _ y: CGFloat = 0, _ radius: CGFloat = 100) -> CGPath {
    CGPath(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius), transform: nil)
}

func probe_CoreGraphics_PathDerived_meadow_dahlia_hazel(_ r: Recorder) {
    let a = circle(0, 0, 60)
    let b = rect(50, 50, 5, 5)
    r.record("forward", a.intersects(b))
    r.record("reverse", b.intersects(a))
}
