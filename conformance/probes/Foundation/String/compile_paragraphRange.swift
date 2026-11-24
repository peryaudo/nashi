// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_paragraphRange(_ r: Recorder) {
    let withRange: (String) -> (Range<String.Index>) -> Range<String.Index> = String.paragraphRange(for:)
    let withClosedRange: (Substring) -> (ClosedRange<String.Index>) -> Range<String.Index> = Substring.paragraphRange(for:)
    _ = (withRange, withClosedRange)

    r.record("compiled", true)
}
