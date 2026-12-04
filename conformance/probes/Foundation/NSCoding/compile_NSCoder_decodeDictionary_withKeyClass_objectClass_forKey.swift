// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeDictionary(withKeyClass:objectClass:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeDictionary_withKeyClass_objectClass_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (NSString.Type, NSNumber.Type, String) -> [NSString: NSNumber]? = NSCoder.decodeDictionary(withKeyClass:objectClass:forKey:)
    _ = f
    r.record("compiled", true)
}
