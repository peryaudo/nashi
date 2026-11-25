// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_conformances_Options(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SetAlgebra>(_: T.Type) -> Bool
    where T.RawValue == UInt, T.Element == T, T.ArrayLiteralElement == T { true }
    r.record("conforms", need(ISO8601DateFormatter.Options.self))
}
