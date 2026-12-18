// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.components.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_components(_ r: Recorder) {
    let _: (CGColor) -> [CGFloat]? = { $0.components }
    r.record("compiled", true)
}
