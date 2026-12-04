// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass:objectClass:from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedDictionary_ofKeyClass_objectClass_from(_ r: Recorder) {
    let f: (NSString.Type, NSNumber.Type, Data) throws -> [NSString: NSNumber]? = NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass:objectClass:from:)
    _ = f
    r.record("compiled", true)
}
