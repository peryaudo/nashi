// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encodeEncodable(_:forKey:), in another form than the public probe compile_NSKeyedArchiver_encodeEncodable_forKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encodeEncodable_forKey_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let f: ([String], String) throws -> Void = archiver.encodeEncodable(_:forKey:)
    _ = f
    r.record("compiled", true)
}
