// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDeallocateMemoryPages(_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSDeallocateMemoryPages(_ r: Recorder) {
    let ref = NSDeallocateMemoryPages(_:_:)
    _ = ref
    r.record("compiled", true)
}
