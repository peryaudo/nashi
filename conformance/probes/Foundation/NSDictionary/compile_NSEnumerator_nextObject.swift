// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator.nextObject(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_nextObject(_ r: Recorder) {
    let f: (NSEnumerator) -> () -> Any? = NSEnumerator.nextObject
    _ = f
    r.record("compiled", true)
}
