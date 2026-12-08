// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_arrayLiteral: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_arrayLiteral(_ r: Recorder) {
    let f: (Any, Any) -> NSOrderedSet = { NSOrderedSet(arrayLiteral: $0, $1) }
    _ = f
    r.record("compiled", true)
}
