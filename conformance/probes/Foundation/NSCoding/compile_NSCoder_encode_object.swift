// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encode(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encode_object(_ r: Recorder) {
    let f: (NSCoder) -> (Any?) -> Void = NSCoder.encode(_:)
    _ = f
    r.record("compiled", true)
}
