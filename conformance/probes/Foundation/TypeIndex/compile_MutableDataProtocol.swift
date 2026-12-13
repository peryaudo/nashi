// SPDX-License-Identifier: Apache-2.0
// Compile probe of MutableDataProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_MutableDataProtocol(_ r: Recorder) {
    func check<T: MutableDataProtocol>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
