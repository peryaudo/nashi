// SPDX-License-Identifier: Apache-2.0
// Compile probe of MutableDataProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_MutableDataProtocol(_ r: Recorder) {
    let type: Any.Type = (any MutableDataProtocol).self
    _ = type
    r.record("compiled", true)
}
