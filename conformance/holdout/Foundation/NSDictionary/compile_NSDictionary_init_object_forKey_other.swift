// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(object:forKey:), in another form than the public probe compile_NSDictionary_init_object_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_object_forKey_other(_ r: Recorder) {
    let d = NSDictionary(object: NSString(string: "v"), forKey: NSString(string: "k"))
    let value: NSDictionary = d
    _ = value
    r.record("compiled", true)
}
