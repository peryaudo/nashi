// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeBytes(_:length:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeBytes_length(_ r: Recorder) {
    let f: (NSCoder) -> (UnsafeRawPointer?, Int) -> Void = NSCoder.encodeBytes(_:length:)
    _ = f
    r.record("compiled", true)
}
