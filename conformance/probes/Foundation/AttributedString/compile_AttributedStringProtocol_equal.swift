// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.==(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_equal(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T, _ y: AttributedString) -> Bool {
        x == y
    }
    r.record("compiled", true)
}
