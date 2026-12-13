// SPDX-License-Identifier: Apache-2.0
// Compile probe of NetServiceBrowserDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NetServiceBrowserDelegate(_ r: Recorder) {
    let type: Any.Type = (any NetServiceBrowserDelegate).self
    _ = type
    r.record("compiled", true)
}
