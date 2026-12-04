// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeFloat(forKey:), in another form than the public probe compile_NSKeyedUnarchiver_decodeFloat_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeFloat_forKey_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (String) -> Float = unarchiver.decodeFloat(forKey:)
    _ = f
    r.record("compiled", true)
}
