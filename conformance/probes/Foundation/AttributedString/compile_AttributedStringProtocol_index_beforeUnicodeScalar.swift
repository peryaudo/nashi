// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.index(beforeUnicodeScalar:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_index_beforeUnicodeScalar(
    _ r: Recorder
) {
    func check<T: AttributedStringProtocol>(_ x: T, _ index: AttributedString.Index) -> AttributedString.Index
    {
        x.index(beforeUnicodeScalar: index)
    }
    r.record("compiled", true)
}
