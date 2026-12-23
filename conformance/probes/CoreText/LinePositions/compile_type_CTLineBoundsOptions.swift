// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_type_CTLineBoundsOptions(_ r: Recorder) {
    let _: CTLineBoundsOptions.Type = CTLineBoundsOptions.self
    r.record("compiled", true)
}
