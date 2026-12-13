// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMachPortDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMachPortDelegate(_ r: Recorder) {
    func check<T: NSMachPortDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
