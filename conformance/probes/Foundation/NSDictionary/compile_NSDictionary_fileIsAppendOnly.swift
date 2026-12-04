// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileIsAppendOnly(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileIsAppendOnly(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Bool = NSDictionary.fileIsAppendOnly
    _ = f
    r.record("compiled", true)
}
