// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.encodeCInt(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_encodeCInt_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (Int32, String) -> Void = NSCoder.encodeCInt(_:forKey:)
    _ = f
    r.record("compiled", true)
}
