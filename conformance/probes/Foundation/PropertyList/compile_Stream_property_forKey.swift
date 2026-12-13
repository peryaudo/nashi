// SPDX-License-Identifier: Apache-2.0
// Compile probe of Stream.property(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_Stream_property_forKey(_ r: Recorder) {
    let f: (Stream) -> (Stream.PropertyKey) -> AnyObject? = Stream.property(forKey:)
    _ = f
    r.record("compiled", true)
}
