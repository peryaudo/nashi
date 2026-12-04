// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeArrayOfObjects(ofClasses:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeArrayOfObjects_ofClasses_forKey(_ r: Recorder) {
    let f: (NSCoder) -> ([AnyClass], String) -> [Any]? = NSCoder.decodeArrayOfObjects(ofClasses:forKey:)
    _ = f
    r.record("compiled", true)
}
