// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeDictionary(withKeysOfClasses:objectsOfClasses:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeDictionary_withKeysOfClasses_objectsOfClasses_forKey(_ r: Recorder) {
    let f: (NSCoder) -> ([AnyClass], [AnyClass], String) -> [AnyHashable: Any]? = NSCoder.decodeDictionary(withKeysOfClasses:objectsOfClasses:forKey:)
    _ = f
    r.record("compiled", true)
}
