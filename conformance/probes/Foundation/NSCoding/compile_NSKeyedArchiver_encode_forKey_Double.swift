// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encode(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encode_forKey_Double(_ r: Recorder) {
    let f: (NSKeyedArchiver) -> (Double, String) -> Void = NSKeyedArchiver.encode(_:forKey:)
    _ = f
    r.record("compiled", true)
}
