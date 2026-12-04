// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeObject(of:forKey:), in another form than the public probe compile_NSCoder_decodeObject_of_forKey_type.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeObject_of_forKey_type_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (NSNumber.Type, String) -> NSNumber? = unarchiver.decodeObject(of:forKey:)
    _ = f
    r.record("compiled", true)
}
