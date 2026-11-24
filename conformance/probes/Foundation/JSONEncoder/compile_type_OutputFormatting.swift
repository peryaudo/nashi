// SPDX-License-Identifier: Apache-2.0
// Compile probe: OutputFormatting is an option set over UInt with the documented conformances.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_type_OutputFormatting(_ r: Recorder) {
    func need<T: OptionSet & SetAlgebra & RawRepresentable & ExpressibleByArrayLiteral & Equatable & Sendable>(_: T.Type)
    where T.RawValue == UInt, T.Element == T {}
    need(JSONEncoder.OutputFormatting.self)
    r.record("compiles", true)
}
