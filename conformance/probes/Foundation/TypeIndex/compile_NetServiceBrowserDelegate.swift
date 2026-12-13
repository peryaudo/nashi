// SPDX-License-Identifier: Apache-2.0
// Compile probe of NetServiceBrowserDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NetServiceBrowserDelegate(_ r: Recorder) {
    func check<T: NetServiceBrowserDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
