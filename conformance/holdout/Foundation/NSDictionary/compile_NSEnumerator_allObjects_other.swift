// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator.allObjects, in another form than the public probe compile_NSEnumerator_allObjects.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_allObjects_other(_ r: Recorder) {
    let objects: [Any] = NSDictionary().objectEnumerator().allObjects
    _ = objects
    r.record("compiled", true)
}
