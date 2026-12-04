// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.objects(forKeys:notFoundMarker:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_objects_forKeys_notFoundMarker(_ r: Recorder) {
    let f: (NSDictionary) -> ([Any], Any) -> [Any] = NSDictionary.objects(forKeys:notFoundMarker:)
    _ = f
    r.record("compiled", true)
}
