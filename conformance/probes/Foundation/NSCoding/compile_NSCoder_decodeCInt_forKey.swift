// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCoder.decodeCInt(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSCoder_decodeCInt_forKey(_ r: Recorder) {
    let f: (NSCoder) -> (String) -> Int32 = NSCoder.decodeCInt(forKey:)
    _ = f
    r.record("compiled", true)
}
