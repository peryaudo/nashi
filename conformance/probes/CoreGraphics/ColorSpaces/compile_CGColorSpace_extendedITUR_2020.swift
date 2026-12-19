// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_extendedITUR_2020(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.extendedITUR_2020 }
    r.record("compiled", true)
}
