// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(set:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_set_2(_ r: Recorder) {
    let f: (NSSet) -> NSSet = { NSSet(set: $0) }
    _ = f
    r.record("compiled", true)
}
