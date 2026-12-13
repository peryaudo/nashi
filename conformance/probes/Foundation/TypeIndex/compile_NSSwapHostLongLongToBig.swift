// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSwapHostLongLongToBig(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSSwapHostLongLongToBig(_ r: Recorder) {
    let ref = NSSwapHostLongLongToBig(_:)
    _ = ref
    r.record("compiled", true)
}
