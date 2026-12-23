// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineBoundsOptions_excludeTypographicLeading(_ r: Recorder) {
    let _: CTLineBoundsOptions = .excludeTypographicLeading
    r.record("compiled", true)
}
