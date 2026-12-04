// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeTopLevelObject(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeTopLevelObject_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) throws -> Any? = NSCoder.decodeTopLevelObject(forKey:)
    _ = f
    r.record("compiled", true)
}
