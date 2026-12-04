// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.failWithError(_:), in another form than the public probe compile_NSCoder_failWithError.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_failWithError_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    let f: (any Error) -> Void = unarchiver.failWithError(_:)
    _ = f
    r.record("compiled", true)
}
