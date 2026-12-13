// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLittleDoubleToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLittleDoubleToHost(_ r: Recorder) {
    let ref = NSSwapLittleDoubleToHost(_:)
    _ = ref
    r.record("compiled", true)
}
