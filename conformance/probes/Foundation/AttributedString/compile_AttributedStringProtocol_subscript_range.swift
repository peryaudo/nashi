// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_subscript_range(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T, _ range: Range<AttributedString.Index>)
        -> AttributedSubstring
    {
        x[range]
    }
    r.record("compiled", true)
}
