// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_copy_with(_ r: Recorder) {
    let f: (NSURL) -> (NSZone?) -> Any = NSURL.copy(with:)
    _ = f
    r.record("compiled", true)
}
