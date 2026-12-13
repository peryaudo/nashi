// SPDX-License-Identifier: Apache-2.0
// Compile probe of PropertyListDecoder: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PropertyListDecoder(_ r: Recorder) {
    let type: AnyObject.Type = PropertyListDecoder.self
    _ = type
    r.record("compiled", true)
}
