// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSPageSize(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSPageSize(_ r: Recorder) {
    let ref = NSPageSize
    _ = ref
    r.record("compiled", true)
}
