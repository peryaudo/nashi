// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_enumerateSubstrings(_ r: Recorder) {
    typealias Body = (String?, Range<String.Index>, Range<String.Index>, inout Bool) -> Void
    let withRange: (String) -> (Range<String.Index>, String.EnumerationOptions, @escaping Body) -> Void = String.enumerateSubstrings(in:options:_:)
    let withClosedRange: (Substring) -> (ClosedRange<String.Index>, String.EnumerationOptions, @escaping Body) -> Void = Substring.enumerateSubstrings(in:options:_:)
    _ = (withRange, withClosedRange)

    r.record("compiled", true)
}
