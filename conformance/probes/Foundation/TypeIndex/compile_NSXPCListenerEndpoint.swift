// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSXPCListenerEndpoint: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSXPCListenerEndpoint(_ r: Recorder) {
    let type: AnyObject.Type = NSXPCListenerEndpoint.self
    _ = type
    r.record("compiled", true)
}
