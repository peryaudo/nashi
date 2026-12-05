// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(arrayLiteral:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_arrayLiteral(_ r: Recorder) {
    let f: (Any, Any) -> NSArray = { NSArray(arrayLiteral: $0, $1) }
    _ = f
    r.record("compiled", true)
}
