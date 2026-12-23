// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineBoundsOptions_init(_ r: Recorder) {
    let _: () -> CTLineBoundsOptions = CTLineBoundsOptions.init
    r.record("compiled", true)
}
