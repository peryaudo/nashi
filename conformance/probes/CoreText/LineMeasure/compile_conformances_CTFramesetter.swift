// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_conformances_CTFramesetter(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CTFramesetter.self)
    r.record("compiled", true)
}
