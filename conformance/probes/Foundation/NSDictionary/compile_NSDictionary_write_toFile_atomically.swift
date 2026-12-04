// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.write(toFile:atomically:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_write_toFile_atomically(_ r: Recorder) {
    let f: (NSDictionary) -> (String, Bool) -> Bool = NSDictionary.write(toFile:atomically:)
    _ = f
    r.record("compiled", true)
}
