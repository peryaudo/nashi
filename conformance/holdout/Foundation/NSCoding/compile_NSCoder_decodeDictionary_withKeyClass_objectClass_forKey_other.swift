// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeDictionary(withKeyClass:objectClass:forKey:), in another form than the public probe compile_NSCoder_decodeDictionary_withKeyClass_objectClass_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeDictionary_withKeyClass_objectClass_forKey_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (NSString.Type, NSString.Type, String) -> [NSString: NSString]? = unarchiver.decodeDictionary(withKeyClass:objectClass:forKey:)
    _ = f
    r.record("compiled", true)
}
