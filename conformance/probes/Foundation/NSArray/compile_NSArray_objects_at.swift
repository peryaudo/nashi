// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.objects(at:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_objects_at(_ r: Recorder) {
    let f: (NSArray, IndexSet) -> [Any] = { $0.objects(at: $1) }
    _ = f
    r.record("compiled", true)
}
