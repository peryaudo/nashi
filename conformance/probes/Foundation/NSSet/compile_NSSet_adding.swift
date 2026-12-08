// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.adding(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_adding(_ r: Recorder) {
    let f: (NSSet, Any) -> Set<AnyHashable> = { $0.adding($1) }
    _ = f
    r.record("compiled", true)
}
