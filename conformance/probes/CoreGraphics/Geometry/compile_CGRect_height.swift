// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_height(_ r: Recorder) {
    let _: (CGRect) -> CGFloat = { $0.height }
    r.record("compiled", true)
}
