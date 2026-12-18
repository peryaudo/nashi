// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.black.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_black(_ r: Recorder) {
    let _: () -> CGColor = { CGColor.black }
    r.record("compiled", true)
}
