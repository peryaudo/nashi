// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.clear.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_clear(_ r: Recorder) {
    let _: () -> CGColor = { CGColor.clear }
    r.record("compiled", true)
}
