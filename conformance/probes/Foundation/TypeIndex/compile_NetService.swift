// SPDX-License-Identifier: Apache-2.0
// Compile probe of NetService: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NetService(_ r: Recorder) {
    let type: AnyObject.Type = NetService.self
    _ = type
    r.record("compiled", true)
}
