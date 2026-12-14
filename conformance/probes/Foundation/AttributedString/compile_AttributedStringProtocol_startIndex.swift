// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.startIndex.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_startIndex(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T) -> AttributedString.Index {
        x.startIndex
    }
    r.record("compiled", true)
}
