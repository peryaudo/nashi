// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.objects(forKeys:notFoundMarker:), in another form than the public probe compile_NSDictionary_objects_forKeys_notFoundMarker.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_objects_forKeys_notFoundMarker_other(_ r: Recorder) {
    let f: (NSDictionary, [Any], Any) -> [Any] = { $0.objects(forKeys: $1, notFoundMarker: $2) }
    _ = f
    r.record("compiled", true)
}
