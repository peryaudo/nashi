// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_isEqual(_ r: Recorder) {
    let f: (NSURL) -> (Any?) -> Bool = NSURL.isEqual(_:)
    _ = f
    r.record("compiled", true)
}
