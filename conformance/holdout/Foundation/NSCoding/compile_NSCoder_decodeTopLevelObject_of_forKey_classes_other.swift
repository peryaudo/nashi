// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeTopLevelObject(of:forKey:), in another form than the public probe compile_NSCoder_decodeTopLevelObject_of_forKey_classes.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeTopLevelObject_of_forKey_classes_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: ([AnyClass]?, String) throws -> Any? = unarchiver.decodeTopLevelObject(of:forKey:)
    _ = f
    r.record("compiled", true)
}
