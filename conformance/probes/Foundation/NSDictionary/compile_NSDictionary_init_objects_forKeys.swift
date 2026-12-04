// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(objects:forKeys:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_objects_forKeys(_ r: Recorder) {
    let f: ([Any], [any NSCopying]) -> NSDictionary = NSDictionary.init(objects:forKeys:)
    _ = f
    r.record("compiled", true)
}
