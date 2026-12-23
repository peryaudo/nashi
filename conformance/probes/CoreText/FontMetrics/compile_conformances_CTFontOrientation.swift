// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_conformances_CTFontOrientation(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
    need(CTFontOrientation.self)
    r.record("compiled", true)
}
