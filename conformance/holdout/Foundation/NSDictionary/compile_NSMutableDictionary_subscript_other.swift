// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.subscript(_:) with a key of type Any, read and set, in another form than the public probe compile_NSMutableDictionary_subscript.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_subscript_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    let key: Any = NSString(string: "a")
    let set: () -> Void = { m[key] = NSNumber(value: 1) }
    let get: () -> Any? = { m[key] }
    _ = (set, get)
    r.record("compiled", true)
}
