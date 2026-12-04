// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeObject(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeObject_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (String) -> Any? = NSKeyedUnarchiver.decodeObject(forKey:)
    _ = f
    r.record("compiled", true)
}
