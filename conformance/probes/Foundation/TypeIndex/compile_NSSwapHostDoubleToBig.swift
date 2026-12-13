// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostDoubleToBig(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostDoubleToBig(_ r: Recorder) {
    let ref = NSSwapHostDoubleToBig(_:)
    _ = ref
    r.record("compiled", true)
}
