// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeBytes(withReturnedLength:), in another form than the public probe compile_NSCoder_decodeBytes_withReturnedLength.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeBytes_withReturnedLength_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? = unarchiver.decodeBytes(withReturnedLength:)
    _ = f
    r.record("compiled", true)
}
