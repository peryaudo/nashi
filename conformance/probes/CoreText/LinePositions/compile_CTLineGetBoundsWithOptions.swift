// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_CTLineGetBoundsWithOptions(_ r: Recorder) {
    let _: (CTLine, CTLineBoundsOptions) -> CGRect = CTLineGetBoundsWithOptions
    r.record("compiled", true)
}
