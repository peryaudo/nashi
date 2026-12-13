// SPDX-License-Identifier: Apache-2.0
// Compile probe of PortDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PortDelegate(_ r: Recorder) {
    func check<T: PortDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
