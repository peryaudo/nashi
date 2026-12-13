// SPDX-License-Identifier: Apache-2.0
// Compile probe of NetServiceBrowser: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NetServiceBrowser(_ r: Recorder) {
    let type: AnyObject.Type = NetServiceBrowser.self
    _ = type
    r.record("compiled", true)
}
