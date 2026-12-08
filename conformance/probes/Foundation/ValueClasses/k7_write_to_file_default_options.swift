// SPDX-License-Identifier: Apache-2.0
// K7: write(toFile:options:) with options left out.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_write_to_file_default_options(_ r: Recorder) {
    let f: (NSData, String) throws -> Void = { try $0.write(toFile: $1) }
    _ = f
    r.record("compiled", true)
}
