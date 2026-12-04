// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedUnarchiver.decodeTopLevelDecodable(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedUnarchiver_decodeTopLevelDecodable_forKey(_ r: Recorder) {
    let f: (NSKeyedUnarchiver) -> (Int.Type, String) throws -> Int? = NSKeyedUnarchiver.decodeTopLevelDecodable(_:forKey:)
    _ = f
    r.record("compiled", true)
}
