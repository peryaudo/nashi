// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(objects:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_objects(_ r: Recorder) {
    let f: (Any, Any) -> NSSet = { NSSet(objects: $0, $1) }
    _ = f
    r.record("compiled", true)
}
