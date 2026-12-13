// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapLittleFloatToHost(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapLittleFloatToHost(_ r: Recorder) {
    let ref = NSSwapLittleFloatToHost(_:)
    _ = ref
    r.record("compiled", true)
}
