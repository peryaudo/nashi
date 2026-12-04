// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeTopLevelObject(of:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeTopLevelObject_of_forKey_classes(_ r: Recorder) {
    let f: (NSCoder) -> ([AnyClass]?, String) throws -> Any? = NSCoder.decodeTopLevelObject(of:forKey:)
    _ = f
    r.record("compiled", true)
}
