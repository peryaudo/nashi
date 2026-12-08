// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.objects(passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_objects_passingTest(_ r: Recorder) {
    let f: (NSSet, (Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> = { s, b in s.objects(passingTest: b) }
    _ = f
    r.record("compiled", true)
}
