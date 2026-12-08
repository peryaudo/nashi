// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_appendingPathComponent_isDirectory(_ r: Recorder) {
    let f: (NSURL) -> (String, Bool) -> URL? = NSURL.appendingPathComponent(_:isDirectory:)
    _ = f
    r.record("compiled", true)
}
