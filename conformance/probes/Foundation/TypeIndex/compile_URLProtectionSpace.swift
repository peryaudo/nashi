// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLProtectionSpace: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLProtectionSpace(_ r: Recorder) {
    let type: AnyObject.Type = URLProtectionSpace.self
    _ = type
    r.record("compiled", true)
}
