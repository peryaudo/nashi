// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_infinite(_ r: Recorder) {
    let _: () -> CGRect = { CGRect.infinite }
    r.record("compiled", true)
}
