// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.addingObjects(from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_addingObjects_from(_ r: Recorder) {
    let f: (NSArray, [Any]) -> [Any] = { $0.addingObjects(from: $1) }
    _ = f
    r.record("compiled", true)
}
