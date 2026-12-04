// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.write(to:), in another form than the public probe compile_NSDictionary_write_to.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_write_to_other(_ r: Recorder) {
    let f: (NSDictionary, URL) throws -> Void = { try $0.write(to: $1) }
    _ = f
    r.record("compiled", true)
}
