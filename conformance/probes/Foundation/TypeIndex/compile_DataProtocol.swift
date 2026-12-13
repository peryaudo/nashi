// SPDX-License-Identifier: Apache-2.0
// Compile probe of DataProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_DataProtocol(_ r: Recorder) {
    let type: Any.Type = (any DataProtocol).self
    _ = type
    r.record("compiled", true)
}
