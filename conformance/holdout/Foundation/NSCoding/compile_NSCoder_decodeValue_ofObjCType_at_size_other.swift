// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeValue(ofObjCType:at:size:), in another form than the public probe compile_NSCoder_decodeValue_ofObjCType_at_size.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeValue_ofObjCType_at_size_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (UnsafePointer<CChar>, UnsafeMutableRawPointer, Int) -> Void = unarchiver.decodeValue(ofObjCType:at:size:)
    _ = f
    r.record("compiled", true)
}
