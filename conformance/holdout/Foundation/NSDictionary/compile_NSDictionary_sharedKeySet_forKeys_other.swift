// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.sharedKeySet(forKeys:), in another form than the public probe compile_NSDictionary_sharedKeySet_forKeys.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_sharedKeySet_forKeys_other(_ r: Recorder) {
    let set: Any = NSDictionary.sharedKeySet(forKeys: [NSString(string: "a")])
    _ = set
    r.record("compiled", true)
}
