// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_union(_ r: Recorder) {
    let _: (CGRect, CGRect) -> CGRect = { $0.union($1) }
    r.record("compiled", true)
}
