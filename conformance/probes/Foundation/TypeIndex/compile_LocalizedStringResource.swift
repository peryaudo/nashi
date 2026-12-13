// SPDX-License-Identifier: Apache-2.0
// Compile probe of LocalizedStringResource: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_LocalizedStringResource(_ r: Recorder) {
    let type: Any.Type = LocalizedStringResource.self
    _ = type
    r.record("compiled", true)
}
