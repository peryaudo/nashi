// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses:objectsOfClasses:from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_unarchivedDictionary_keysOfClasses_objectsOfClasses_from(_ r: Recorder) {
    let f: ([AnyClass], [AnyClass], Data) throws -> [AnyHashable: Any]? = NSKeyedUnarchiver.unarchivedDictionary(keysOfClasses:objectsOfClasses:from:)
    _ = f
    r.record("compiled", true)
}
