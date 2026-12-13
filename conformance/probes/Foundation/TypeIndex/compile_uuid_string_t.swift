// SPDX-License-Identifier: Apache-2.0
// Compile probe of uuid_string_t: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_uuid_string_t(_ r: Recorder) {
    let size = MemoryLayout<uuid_string_t>.size
    _ = size
    r.record("compiled", true)
}
