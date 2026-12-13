// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAllocateMemoryPages(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSAllocateMemoryPages(_ r: Recorder) {
    let ref = NSAllocateMemoryPages(_:)
    _ = ref
    r.record("compiled", true)
}
