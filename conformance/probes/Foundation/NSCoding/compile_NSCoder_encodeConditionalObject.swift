// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeConditionalObject(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeConditionalObject(_ r: Recorder) {
    let f: (NSCoder) -> (Any?) -> Void = NSCoder.encodeConditionalObject(_:)
    _ = f
    r.record("compiled", true)
}
