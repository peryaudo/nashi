// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.write(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_write_to(_ r: Recorder) {
    let f: (NSDictionary) -> (URL) throws -> Void = NSDictionary.write(to:)
    _ = f
    r.record("compiled", true)
}
