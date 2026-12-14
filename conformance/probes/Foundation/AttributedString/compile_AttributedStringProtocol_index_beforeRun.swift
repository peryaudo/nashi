// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.index(beforeRun:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_index_beforeRun(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T, _ index: AttributedString.Index) -> AttributedString.Index
    {
        x.index(beforeRun: index)
    }
    r.record("compiled", true)
}
