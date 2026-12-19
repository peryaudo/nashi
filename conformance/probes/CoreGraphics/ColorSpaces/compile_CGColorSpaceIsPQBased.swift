// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpaceIsPQBased(_ r: Recorder) {
    let _: (CGColorSpace) -> Bool = CGColorSpaceIsPQBased
    r.record("compiled", true)
}
