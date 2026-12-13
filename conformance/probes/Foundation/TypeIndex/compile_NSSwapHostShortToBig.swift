// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostShortToBig(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostShortToBig(_ r: Recorder) {
    let ref = NSSwapHostShortToBig(_:)
    _ = ref
    r.record("compiled", true)
}
