// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_operator_equal(_ r: Recorder) {
    let _: (CGSize, CGSize) -> Bool = (==)
    r.record("compiled", true)
}
