// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineBoundsOptions_init_rawValue(_ r: Recorder) {
    let _: (CFOptionFlags) -> CTLineBoundsOptions = CTLineBoundsOptions.init(rawValue:)
    r.record("compiled", true)
}
