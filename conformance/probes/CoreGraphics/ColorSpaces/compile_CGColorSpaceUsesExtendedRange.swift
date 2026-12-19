// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpaceUsesExtendedRange(_ r: Recorder) {
    let _: (CGColorSpace) -> Bool = CGColorSpaceUsesExtendedRange
    r.record("compiled", true)
}
