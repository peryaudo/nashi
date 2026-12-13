// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMachPortDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMachPortDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSMachPortDelegate).self
    _ = type
    r.record("compiled", true)
}
