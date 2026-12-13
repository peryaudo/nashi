// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCopyMemoryPages(_:_:_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSCopyMemoryPages(_ r: Recorder) {
    let ref = NSCopyMemoryPages(_:_:_:)
    _ = ref
    r.record("compiled", true)
}
