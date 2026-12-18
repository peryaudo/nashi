// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_zero(_ r: Recorder) {
    let _: () -> CGSize = { CGSize.zero }
    r.record("compiled", true)
}
