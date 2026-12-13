// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMachPort: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMachPort(_ r: Recorder) {
    let type: AnyObject.Type = NSMachPort.self
    _ = type
    r.record("compiled", true)
}
