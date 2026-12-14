// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.index(_:offsetByRuns:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_index_offsetByRuns(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T, _ index: AttributedString.Index, _ distance: Int)
        -> AttributedString.Index
    {
        x.index(index, offsetByRuns: distance)
    }
    r.record("compiled", true)
}
