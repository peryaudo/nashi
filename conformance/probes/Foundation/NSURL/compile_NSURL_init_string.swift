// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_init_string(_ r: Recorder) {
    let f: (String) -> NSURL? = NSURL.init(string:)
    _ = f
    r.record("compiled", true)
}
