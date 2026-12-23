// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTFrameGetPath(_ r: Recorder) {
    let _: (CTFrame) -> CGPath = CTFrameGetPath
    r.record("compiled", true)
}
