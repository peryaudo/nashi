// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_PathDerived_pattern_outline_seam_full(_ r: Recorder) {
    let path = CGMutablePath()
    path.move(to: .zero)
    path.addLine(to: CGPoint(x: 64, y: 0))
    path.addLine(to: CGPoint(x: 64, y: 64))
    path.addLine(to: CGPoint(x: 0, y: 64))
    path.closeSubpath()
    let outline = path.copy(dashingWithPhase: 0, lengths: [300, 20])
        .copy(strokingWithWidth: 16, lineCap: .butt, lineJoin: .miter, miterLimit: 10)
    let points = [
        CGPoint(x: -6, y: -6), CGPoint(x: 6, y: -6),
        CGPoint(x: -6, y: 6), CGPoint(x: 6, y: 6),
        CGPoint(x: 70, y: -6), CGPoint(x: 32, y: 32)
    ]
    r.record("contains", points.map { outline.contains($0, using: .winding) })
}
