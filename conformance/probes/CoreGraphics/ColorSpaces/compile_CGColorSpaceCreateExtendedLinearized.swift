// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpaceCreateExtendedLinearized(_ r: Recorder) {
    let _: (CGColorSpace) -> CGColorSpace? = CGColorSpaceCreateExtendedLinearized
    r.record("compiled", true)
}
