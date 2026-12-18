// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_maxY(_ r: Recorder) {
    let _: (CGRect) -> CGFloat = { $0.maxY }
    r.record("compiled", true)
}
