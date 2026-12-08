// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_init_fileURLWithPath(_ r: Recorder) {
    let f: (String) -> NSURL = NSURL.init(fileURLWithPath:)
    _ = f
    r.record("compiled", true)
}
