// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_init_fileURLWithPath_relativeToURL(_ r: Recorder) {
    let f: (String, URL?) -> NSURL = NSURL.init(fileURLWithPath:relativeToURL:)
    _ = f
    r.record("compiled", true)
}
