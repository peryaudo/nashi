// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSLogPageSize(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSLogPageSize(_ r: Recorder) {
    let ref = NSLogPageSize
    _ = ref
    r.record("compiled", true)
}
