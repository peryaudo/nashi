// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCListenerDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCListenerDelegate(_ r: Recorder) {
    func check<T: NSXPCListenerDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
