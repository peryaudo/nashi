// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_init_absoluteURLWithDataRepresentation_relativeToURL(_ r: Recorder) {
    let f: (Data, URL?) -> NSURL = NSURL.init(absoluteURLWithDataRepresentation:relativeToURL:)
    _ = f
    r.record("compiled", true)
}
