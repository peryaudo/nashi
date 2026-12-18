// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.numberOfComponents.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_numberOfComponents(_ r: Recorder) {
    let _: (CGColor) -> Int = { $0.numberOfComponents }
    r.record("compiled", true)
}
