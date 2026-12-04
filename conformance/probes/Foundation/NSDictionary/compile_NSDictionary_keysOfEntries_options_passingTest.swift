// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.keysOfEntries(options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_keysOfEntries_options_passingTest(_ r: Recorder) {
    let f: (NSDictionary) -> (NSEnumerationOptions, (Any, Any, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Set<AnyHashable> = NSDictionary.keysOfEntries(options:passingTest:)
    _ = f
    r.record("compiled", true)
}
