// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.white.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_white(_ r: Recorder) {
    let _: () -> CGColor = { CGColor.white }
    r.record("compiled", true)
}
