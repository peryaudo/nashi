// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeArrayOfObjects(ofClass:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeArrayOfObjects_ofClass_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (NSString.Type, String) -> [NSString]? = NSCoder.decodeArrayOfObjects(ofClass:forKey:)
    _ = f
    r.record("compiled", true)
}
