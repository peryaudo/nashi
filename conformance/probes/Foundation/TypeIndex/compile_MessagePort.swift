// SPDX-License-Identifier: Apache-2.0
// Compile probe of MessagePort: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_MessagePort(_ r: Recorder) {
    let type: AnyObject.Type = MessagePort.self
    _ = type
    r.record("compiled", true)
}
