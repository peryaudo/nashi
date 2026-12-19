// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_cropping(_ r: Recorder) {
    let _: (CGImage, CGRect) -> CGImage? = { $0.cropping(to: $1) }
    r.record("compiles", true)
}
