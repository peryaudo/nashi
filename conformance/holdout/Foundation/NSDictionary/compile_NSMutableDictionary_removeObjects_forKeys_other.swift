// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.removeObjects(forKeys:), in another form than the public probe compile_NSMutableDictionary_removeObjects_forKeys.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_removeObjects_forKeys_other(_ r: Recorder) {
    let f: (NSMutableDictionary, [Any]) -> Void = { $0.removeObjects(forKeys: $1) }
    _ = f
    r.record("compiled", true)
}
