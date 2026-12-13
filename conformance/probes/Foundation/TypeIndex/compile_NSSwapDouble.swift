// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapDouble(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapDouble(_ r: Recorder) {
    let ref = NSSwapDouble(_:)
    _ = ref
    r.record("compiled", true)
}
