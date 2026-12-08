// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_init_coder: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSMutableOrderedSet? = { NSMutableOrderedSet(coder: $0) }
    _ = f
    r.record("compiled", true)
}
