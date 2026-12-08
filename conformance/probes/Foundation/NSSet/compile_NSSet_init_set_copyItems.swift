// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(set:copyItems:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_set_copyItems(_ r: Recorder) {
    let f: (Set<AnyHashable>, Bool) -> NSSet = { NSSet(set: $0, copyItems: $1) }
    _ = f
    r.record("compiled", true)
}
