// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_offsetBy(_ r: Recorder) {
    let _: (CGRect, CGFloat, CGFloat) -> CGRect = { $0.offsetBy(dx: $1, dy: $2) }
    r.record("compiled", true)
}
