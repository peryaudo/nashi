// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_conformances_CFRange(_ r: Recorder) {
    func need<T: BitwiseCopyable & Sendable>(_: T.Type) {}
    need(CFRange.self)
    r.record("compiled", true)
}
