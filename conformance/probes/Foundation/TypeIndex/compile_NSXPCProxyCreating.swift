// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCProxyCreating: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCProxyCreating(_ r: Recorder) {
    let type: Any.Type = (any NSXPCProxyCreating).self
    _ = type
    r.record("compiled", true)
}
