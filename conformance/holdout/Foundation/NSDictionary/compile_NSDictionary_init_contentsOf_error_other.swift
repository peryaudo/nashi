// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(contentsOf:error:), in another form than the public probe compile_NSDictionary_init_contentsOf_error.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_contentsOf_error_other(_ r: Recorder) {
    let f: (URL) throws -> NSDictionary = { try NSDictionary(contentsOf: $0, error: ()) }
    _ = f
    r.record("compiled", true)
}
