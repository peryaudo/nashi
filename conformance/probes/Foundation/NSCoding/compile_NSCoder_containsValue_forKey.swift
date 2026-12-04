// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.containsValue(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_containsValue_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Bool = NSCoder.containsValue(forKey:)
    _ = f
    r.record("compiled", true)
}
