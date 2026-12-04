// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass:objectClass:from:), in another form than the public probe compile_NSKeyedUnarchiver_unarchivedDictionary_ofKeyClass_objectClass_from.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedDictionary_ofKeyClass_objectClass_from_other(_ r: Recorder) {
    let f: (NSString.Type, NSString.Type, Data) throws -> [NSString: NSString]? = NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass:objectClass:from:)
    _ = f
    r.record("compiled", true)
}
