// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func values(_ t: CGAffineTransform) -> [Double] {
    [t.a, t.b, t.c, t.d, t.tx, t.ty].map { Double($0) }
}

func probe_CoreGraphics_CGAffineTransform_sapphire_meadow_cricket(_ r: Recorder) {
    r.record("matrix", values(CGAffineTransform(CGAffineTransformComponents(scale: CGSize(width: 4, height: -2), horizontalShear: 0.5))))
}
