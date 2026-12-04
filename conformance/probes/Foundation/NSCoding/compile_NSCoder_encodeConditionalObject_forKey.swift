// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeConditionalObject(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeConditionalObject_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (Any?, String) -> Void = NSCoder.encodeConditionalObject(_:forKey:)
    _ = f
    r.record("compiled", true)
}
