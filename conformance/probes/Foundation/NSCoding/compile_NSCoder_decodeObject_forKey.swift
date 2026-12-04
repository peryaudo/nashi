// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeObject(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeObject_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Any? = NSCoder.decodeObject(forKey:)
    _ = f
    r.record("compiled", true)
}
