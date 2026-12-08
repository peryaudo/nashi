// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.enumerateRanges(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_enumerateRanges(_ r: Recorder) {
    let f: (NSIndexSet) -> Void = { $0.enumerateRanges({ _, _ in }) }
    _ = f
    r.record("compiled", true)
}
