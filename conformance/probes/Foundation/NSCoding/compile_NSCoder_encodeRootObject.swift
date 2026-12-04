// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeRootObject(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeRootObject(_ r: Recorder) {
    let f: (NSCoder) -> (Any) -> Void = NSCoder.encodeRootObject(_:)
    _ = f
    r.record("compiled", true)
}
