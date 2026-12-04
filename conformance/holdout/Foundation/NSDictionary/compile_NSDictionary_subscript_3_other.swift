// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.subscript(_:) with a key of type Any, read, in another form than the public probe compile_NSDictionary_subscript_3.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_subscript_3_other(_ r: Recorder) {
    let d = NSDictionary()
    let key: Any = NSString(string: "a")
    let value: Any? = d[key]
    _ = value
    r.record("compiled", true)
}
