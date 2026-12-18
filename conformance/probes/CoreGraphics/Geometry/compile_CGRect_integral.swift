// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_integral(_ r: Recorder) {
    let _: (CGRect) -> CGRect = { $0.integral }
    r.record("compiled", true)
}
