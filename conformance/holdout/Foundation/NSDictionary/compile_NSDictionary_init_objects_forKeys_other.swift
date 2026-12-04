// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(objects:forKeys:), in another form than the public probe compile_NSDictionary_init_objects_forKeys.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_objects_forKeys_other(_ r: Recorder) {
    let d = NSDictionary(objects: [NSNumber(value: 1)], forKeys: [NSString(string: "k")])
    let value: NSDictionary = d
    _ = value
    r.record("compiled", true)
}
