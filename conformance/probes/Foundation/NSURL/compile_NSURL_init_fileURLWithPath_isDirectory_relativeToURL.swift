// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_init_fileURLWithPath_isDirectory_relativeToURL(_ r: Recorder) {
    let f: (String, Bool, URL?) -> NSURL = NSURL.init(fileURLWithPath:isDirectory:relativeToURL:)
    _ = f
    r.record("compiled", true)
}
