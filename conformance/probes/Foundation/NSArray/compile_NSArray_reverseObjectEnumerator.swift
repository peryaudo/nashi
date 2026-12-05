// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.reverseObjectEnumerator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_reverseObjectEnumerator(_ r: Recorder) {
    let f: (NSArray) -> () -> NSEnumerator = NSArray.reverseObjectEnumerator
    _ = f
    r.record("compiled", true)
}
