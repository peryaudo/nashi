// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCConnection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCConnection(_ r: Recorder) {
    let type: AnyObject.Type = NSXPCConnection.self
    _ = type
    r.record("compiled", true)
}
