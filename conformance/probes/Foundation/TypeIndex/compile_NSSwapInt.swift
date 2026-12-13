// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapInt(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapInt(_ r: Recorder) {
    let ref = NSSwapInt(_:)
    _ = ref
    r.record("compiled", true)
}
