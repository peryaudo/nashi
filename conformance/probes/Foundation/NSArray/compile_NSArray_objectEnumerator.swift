// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.objectEnumerator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_objectEnumerator(_ r: Recorder) {
    let f: (NSArray) -> () -> NSEnumerator = NSArray.objectEnumerator
    _ = f
    r.record("compiled", true)
}
