// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_absoluteURL_withDataRepresentation_relativeTo(_ r: Recorder) {
    let f: (Data, URL?) -> URL = NSURL.absoluteURL(withDataRepresentation:relativeTo:)
    _ = f
    r.record("compiled", true)
}
