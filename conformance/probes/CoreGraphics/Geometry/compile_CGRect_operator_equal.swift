// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_operator_equal(_ r: Recorder) {
    let _: (CGRect, CGRect) -> Bool = (==)
    r.record("compiled", true)
}
