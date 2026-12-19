// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_copy(_ r: Recorder) {
    let _: (CGImage) -> CGImage? = { $0.copy() }
    r.record("compiles", true)
}
