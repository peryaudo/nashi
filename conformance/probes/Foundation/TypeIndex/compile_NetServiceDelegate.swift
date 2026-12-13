// SPDX-License-Identifier: Apache-2.0
// Compile probe of NetServiceDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NetServiceDelegate(_ r: Recorder) {
    func check<T: NetServiceDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
