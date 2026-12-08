// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.member(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_member(_ r: Recorder) {
    let f: (NSSet, Any) -> Any? = { $0.member($1) }
    _ = f
    r.record("compiled", true)
}
