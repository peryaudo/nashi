// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_shouldInterpolate(_ r: Recorder) {
    let _: (CGImage) -> Bool = { $0.shouldInterpolate }
    r.record("compiles", true)
}
