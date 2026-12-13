// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSecureUnarchiveFromDataTransformer: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSecureUnarchiveFromDataTransformer(_ r: Recorder) {
    let type: AnyObject.Type = NSSecureUnarchiveFromDataTransformer.self
    _ = type
    r.record("compiled", true)
}
