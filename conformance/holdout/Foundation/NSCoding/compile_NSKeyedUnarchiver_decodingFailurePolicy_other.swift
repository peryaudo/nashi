// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodingFailurePolicy, in another form than the public probe compile_NSKeyedUnarchiver_decodingFailurePolicy.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodingFailurePolicy_other(_ r: Recorder) {
    let unarchiver = NSKeyedUnarchiver(forReadingWith: NSKeyedArchiver.archivedData(withRootObject: NSString(string: "o")))
    unarchiver.decodingFailurePolicy = .raiseException
    let value: NSCoder.DecodingFailurePolicy = unarchiver.decodingFailurePolicy
    _ = value
    r.record("compiled", true)
}
