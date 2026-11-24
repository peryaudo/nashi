// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_replacingCharacters(_ r: Recorder) {
    let withRange: (String) -> (Range<String.Index>, Substring) -> String = String.replacingCharacters(in:with:)
    let withClosedRange: (Substring) -> (ClosedRange<String.Index>, String) -> String = Substring.replacingCharacters(in:with:)
    _ = (withRange, withClosedRange)

    r.record("compiled", true)
}
