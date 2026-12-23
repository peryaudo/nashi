// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Typesetter_compile_CTFramesetterCreateWithTypesetter(_ r: Recorder) {
    let _: (CTTypesetter) -> CTFramesetter = CTFramesetterCreateWithTypesetter
    r.record("compiled", true)
}
