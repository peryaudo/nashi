// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostIntToBig(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostIntToBig(_ r: Recorder) {
    let ref = NSSwapHostIntToBig(_:)
    _ = ref
    r.record("compiled", true)
}
