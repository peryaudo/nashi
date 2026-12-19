// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func rect(_ x: CGFloat = 0, _ y: CGFloat = 0, _ w: CGFloat = 100, _ h: CGFloat = 100) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}

func probe_CoreGraphics_PathDerived_meeting_tolerance_milli(_ r: Recorder) {
    let a = rect()
    let near = rect(100 - 1e-3, 0, 50, 50)
    let far = rect(100 + 1e-3, 0, 50, 50)
    r.record("overlapping", a.intersects(near))
    r.record("separated", a.intersects(far))
}
