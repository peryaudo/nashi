// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_equalTo(_ r: Recorder) {
    let _: (CGSize, CGSize) -> Bool = { $0.equalTo($1) }
    r.record("compiled", true)
}
