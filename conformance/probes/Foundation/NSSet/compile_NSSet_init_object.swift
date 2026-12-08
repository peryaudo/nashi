// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(object:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_object(_ r: Recorder) {
    let f: (Any) -> NSSet = { NSSet(object: $0) }
    _ = f
    r.record("compiled", true)
}
