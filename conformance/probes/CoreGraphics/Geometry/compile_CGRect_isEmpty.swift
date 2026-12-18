// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_isEmpty(_ r: Recorder) {
    let _: (CGRect) -> Bool = { $0.isEmpty }
    r.record("compiled", true)
}
