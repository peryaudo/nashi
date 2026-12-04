// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator.nextObject(), in another form than the public probe compile_NSEnumerator_nextObject.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_nextObject_other(_ r: Recorder) {
    let f: (NSEnumerator) -> Any? = { $0.nextObject() }
    _ = f
    r.record("compiled", true)
}
