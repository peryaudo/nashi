// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLError.NetworkUnavailableReason: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLError_NetworkUnavailableReason(_ r: Recorder) {
    let type: Any.Type = URLError.NetworkUnavailableReason.self
    _ = type
    r.record("compiled", true)
}
