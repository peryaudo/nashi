// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodePropertyList(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodePropertyList_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Any? = NSCoder.decodePropertyList(forKey:)
    _ = f
    r.record("compiled", true)
}
