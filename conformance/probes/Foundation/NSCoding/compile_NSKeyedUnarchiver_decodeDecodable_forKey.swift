// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeDecodable(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeDecodable_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (Int.Type, String) -> Int? = NSKeyedUnarchiver.decodeDecodable(_:forKey:)
    _ = f
    r.record("compiled", true)
}
