// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRealMemoryAvailable(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSRealMemoryAvailable(_ r: Recorder) {
    let ref = NSRealMemoryAvailable
    _ = ref
    r.record("compiled", true)
}
