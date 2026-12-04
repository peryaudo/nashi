// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysOfEntries(passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysOfEntries_passingTest(_ r: Recorder) {
    let f: (NSDictionary) -> ((Any, Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> = NSDictionary.keysOfEntries(passingTest:)
    _ = f
    r.record("compiled", true)
}
