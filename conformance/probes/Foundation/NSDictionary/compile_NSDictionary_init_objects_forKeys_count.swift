// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(objects:forKeys:count:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_objects_forKeys_count(_ r: Recorder) {
    let f: (UnsafePointer<AnyObject>?, UnsafePointer<any NSCopying>?, Int) -> NSDictionary = NSDictionary.init(objects:forKeys:count:)
    _ = f
    r.record("compiled", true)
}
