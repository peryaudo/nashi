// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_host(_ r: Recorder) {
    let f: KeyPath<NSURL, String?> = \NSURL.host
    _ = f
    r.record("compiled", true)
}
