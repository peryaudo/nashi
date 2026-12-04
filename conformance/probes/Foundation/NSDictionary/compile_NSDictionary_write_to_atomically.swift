// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.write(to:atomically:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_write_to_atomically(_ r: Recorder) {
    let f: (NSDictionary) -> (URL, Bool) -> Bool = NSDictionary.write(to:atomically:)
    _ = f
    r.record("compiled", true)
}
