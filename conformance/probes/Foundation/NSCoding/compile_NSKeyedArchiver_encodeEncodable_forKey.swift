// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encodeEncodable(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encodeEncodable_forKey(_ r: Recorder) {
    let f: (NSKeyedArchiver) -> (Int, String) throws -> Void = NSKeyedArchiver.encodeEncodable(_:forKey:)
    _ = f
    r.record("compiled", true)
}
