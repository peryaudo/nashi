// SPDX-License-Identifier: Apache-2.0
// Compile probe of NetServiceDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NetServiceDelegate(_ r: Recorder) {
    let type: Any.Type = (any NetServiceDelegate).self
    _ = type
    r.record("compiled", true)
}
