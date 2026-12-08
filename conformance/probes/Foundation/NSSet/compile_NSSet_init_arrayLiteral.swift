// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(arrayLiteral:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_arrayLiteral(_ r: Recorder) {
    let f: (Any, Any) -> NSSet = { NSSet(arrayLiteral: $0, $1) }
    _ = f
    r.record("compiled", true)
}
