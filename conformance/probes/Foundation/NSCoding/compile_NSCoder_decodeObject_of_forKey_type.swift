// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeObject(of:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeObject_of_forKey_type(_ r: Recorder) {
    let f: (NSCoder) -> (NSString.Type, String) -> NSString? = NSCoder.decodeObject(of:forKey:)
    _ = f
    r.record("compiled", true)
}
