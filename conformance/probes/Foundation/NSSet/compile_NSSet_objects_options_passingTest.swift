// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.objects(options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_objects_options_passingTest(_ r: Recorder) {
    let f: (NSSet, NSEnumerationOptions, (Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> = { s, o, b in s.objects(options: o, passingTest: b) }
    let g: (NSSet) -> Set<AnyHashable> = { $0.objects(passingTest: { _, _ in true }) }
    _ = (f, g)
    r.record("compiled", true)
}
