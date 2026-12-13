// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostFloatToBig(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostFloatToBig(_ r: Recorder) {
    let ref = NSSwapHostFloatToBig(_:)
    _ = ref
    r.record("compiled", true)
}
