// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCListenerDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCListenerDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSXPCListenerDelegate).self
    _ = type
    r.record("compiled", true)
}
