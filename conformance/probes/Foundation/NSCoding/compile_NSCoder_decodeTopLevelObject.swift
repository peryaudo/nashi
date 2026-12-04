// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeTopLevelObject(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeTopLevelObject(_ r: Recorder) {
    let f: (NSCoder) -> () throws -> Any? = NSCoder.decodeTopLevelObject
    _ = f
    r.record("compiled", true)
}
