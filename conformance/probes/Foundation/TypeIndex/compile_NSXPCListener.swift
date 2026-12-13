// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCListener: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCListener(_ r: Recorder) {
    let type: AnyObject.Type = NSXPCListener.self
    _ = type
    r.record("compiled", true)
}
