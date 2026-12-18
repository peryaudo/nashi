// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_isInfinite(_ r: Recorder) {
    let _: (CGRect) -> Bool = { $0.isInfinite }
    r.record("compiled", true)
}
