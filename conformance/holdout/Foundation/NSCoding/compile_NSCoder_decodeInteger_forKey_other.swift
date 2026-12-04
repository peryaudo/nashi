// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeInteger(forKey:), in another form than the public probe compile_NSCoder_decodeInteger_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeInteger_forKey_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (String) -> Int = unarchiver.decodeInteger(forKey:)
    _ = f
    r.record("compiled", true)
}
