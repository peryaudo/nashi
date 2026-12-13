// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLittleIntToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLittleIntToHost(_ r: Recorder) {
    let ref = NSSwapLittleIntToHost(_:)
    _ = ref
    r.record("compiled", true)
}
