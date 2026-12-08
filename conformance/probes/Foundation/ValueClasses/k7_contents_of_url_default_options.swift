// SPDX-License-Identifier: Apache-2.0
// K7: init(contentsOf:options:) with options left out, as the throwing form.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k7_contents_of_url_default_options(_ r: Recorder) {
    let f: (URL) throws -> NSData = { try NSData(contentsOf: $0) }
    _ = f
    r.record("compiled", true)
}
