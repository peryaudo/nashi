// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTFramesetterGetTypesetter(_ r: Recorder) {
    let _: (CTFramesetter) -> CTTypesetter = CTFramesetterGetTypesetter
    r.record("compiled", true)
}
