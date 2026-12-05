// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.subscript(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_subscript(_ r: Recorder) {
    let f: (NSArray, Int) -> Any = { $0[$1] }
    _ = f
    r.record("compiled", true)
}
