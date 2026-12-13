// SPDX-License-Identifier: Apache-2.0
// Compile probe of JSONSerialization: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_JSONSerialization(_ r: Recorder) {
    let type: AnyObject.Type = JSONSerialization.self
    _ = type
    r.record("compiled", true)
}
