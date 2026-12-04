// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiver.encodeConditionalObject(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiver_encodeConditionalObject_forKey(_ r: Recorder) {
    let f: (NSKeyedArchiver) -> (Any?, String) -> Void = NSKeyedArchiver.encodeConditionalObject(_:forKey:)
    _ = f
    r.record("compiled", true)
}
