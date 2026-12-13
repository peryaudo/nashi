// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCInterface: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCInterface(_ r: Recorder) {
    let type: AnyObject.Type = NSXPCInterface.self
    _ = type
    r.record("compiled", true)
}
