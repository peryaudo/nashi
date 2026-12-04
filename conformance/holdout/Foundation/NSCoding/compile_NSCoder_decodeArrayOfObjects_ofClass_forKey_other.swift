// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeArrayOfObjects(ofClass:forKey:), in another form than the public probe compile_NSCoder_decodeArrayOfObjects_ofClass_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeArrayOfObjects_ofClass_forKey_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (NSNumber.Type, String) -> [NSNumber]? = unarchiver.decodeArrayOfObjects(ofClass:forKey:)
    _ = f
    r.record("compiled", true)
}
