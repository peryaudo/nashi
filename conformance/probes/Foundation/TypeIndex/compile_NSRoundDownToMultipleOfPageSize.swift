// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSRoundDownToMultipleOfPageSize(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSRoundDownToMultipleOfPageSize(_ r: Recorder) {
    let ref = NSRoundDownToMultipleOfPageSize(_:)
    _ = ref
    r.record("compiled", true)
}
