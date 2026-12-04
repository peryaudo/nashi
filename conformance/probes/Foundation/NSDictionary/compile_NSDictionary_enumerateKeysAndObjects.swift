// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.enumerateKeysAndObjects(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_enumerateKeysAndObjects(_ r: Recorder) {
    let f: (NSDictionary) -> ((Any, Any, UnsafeMutablePointer<ObjCBool>) -> Void) -> Void = NSDictionary.enumerateKeysAndObjects(_:)
    _ = f
    r.record("compiled", true)
}
