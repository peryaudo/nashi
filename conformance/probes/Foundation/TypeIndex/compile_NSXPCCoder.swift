// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCCoder: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCCoder(_ r: Recorder) {
    let type: AnyObject.Type = NSXPCCoder.self
    _ = type
    r.record("compiled", true)
}
