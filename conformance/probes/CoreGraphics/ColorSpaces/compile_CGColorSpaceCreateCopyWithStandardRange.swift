// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpaceCreateCopyWithStandardRange(_ r: Recorder) {
    let _: (CGColorSpace) -> CGColorSpace = CGColorSpaceCreateCopyWithStandardRange
    r.record("compiled", true)
}
