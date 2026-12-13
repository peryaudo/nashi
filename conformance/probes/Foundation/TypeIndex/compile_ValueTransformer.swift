// SPDX-License-Identifier: Apache-2.0
// Compile probe of ValueTransformer: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ValueTransformer(_ r: Recorder) {
    let type: AnyObject.Type = ValueTransformer.self
    _ = type
    r.record("compiled", true)
}
