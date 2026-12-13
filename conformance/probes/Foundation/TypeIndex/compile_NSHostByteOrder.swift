// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSHostByteOrder(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSHostByteOrder(_ r: Recorder) {
    let ref = NSHostByteOrder
    _ = ref
    r.record("compiled", true)
}
