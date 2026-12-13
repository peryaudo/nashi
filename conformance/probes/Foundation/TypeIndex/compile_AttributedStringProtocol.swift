// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_AttributedStringProtocol(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
