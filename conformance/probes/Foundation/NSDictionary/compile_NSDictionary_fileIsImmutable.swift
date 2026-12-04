// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileIsImmutable(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileIsImmutable(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Bool = NSDictionary.fileIsImmutable
    _ = f
    r.record("compiled", true)
}
