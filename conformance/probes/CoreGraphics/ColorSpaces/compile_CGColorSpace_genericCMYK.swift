// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_genericCMYK(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.genericCMYK }
    r.record("compiled", true)
}
