// SPDX-License-Identifier: Apache-2.0
// K7: init(contentsOfFile:options:) with options left out, as the throwing form.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_contents_of_file_default_options(_ r: Recorder) {
    let f: (String) throws -> NSData = { try NSData(contentsOfFile: $0) }
    _ = f
    r.record("compiled", true)
}
