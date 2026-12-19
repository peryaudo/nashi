// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func rect(_ x: CGFloat = 0, _ y: CGFloat = 0, _ w: CGFloat = 100, _ h: CGFloat = 100) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}

func probe_CoreGraphics_PathDerived_meadow_dahlia_dahlia(_ r: Recorder) {
    let a = rect(0, 0, 60, 60)
    let b = rect(30, 30, 60, 60)
    r.record("forward", a.intersects(b))
    r.record("reverse", b.intersects(a))
}
