// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeObject(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeObject(_ r: Recorder) {
    let f: (NSCoder) -> () -> Any? = NSCoder.decodeObject
    _ = f
    r.record("compiled", true)
}
