// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCProxyCreating: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCProxyCreating(_ r: Recorder) {
    func check<T: NSXPCProxyCreating>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
