// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.index(_:offsetByUnicodeScalars:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_index_offsetByUnicodeScalars(
    _ r: Recorder
) {
    func check<T: AttributedStringProtocol>(_ x: T, _ index: AttributedString.Index, _ distance: Int)
        -> AttributedString.Index
    {
        x.index(index, offsetByUnicodeScalars: distance)
    }
    r.record("compiled", true)
}
