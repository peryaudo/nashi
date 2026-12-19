// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func rect(_ x: CGFloat = 0, _ y: CGFloat = 0, _ w: CGFloat = 100, _ h: CGFloat = 100) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}

func probe_CoreGraphics_PathDerived_compile_CGPath_copy_dashingWithPhase_lengths_transform(_ r: Recorder) {
    let p = rect()
    let _: CGPath = p.copy(dashingWithPhase: 0, lengths: [3, 2])
    let _: CGPath = p.copy(dashingWithPhase: 0, lengths: [3, 2], transform: .identity)
    r.record("compiled", true)
}
