// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_conformances_ZeroFormattingBehavior(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) -> Bool where T.RawValue == UInt { true }
    r.record("conforms", need(DateComponentsFormatter.ZeroFormattingBehavior.self))
}
