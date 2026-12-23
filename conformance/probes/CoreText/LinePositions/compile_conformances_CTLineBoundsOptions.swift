// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LinePositions_compile_conformances_CTLineBoundsOptions(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}
    need(CTLineBoundsOptions.self)
    r.record("compiled", true)
}
