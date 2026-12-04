// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encode(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encode_forKey_Float(_ r: Recorder) {
    let f: (NSCoder) -> (Float, String) -> Void = NSCoder.encode(_:forKey:)
    _ = f
    r.record("compiled", true)
}
