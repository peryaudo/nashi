// SPDX-License-Identifier: Apache-2.0
// T2: description of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t2_description_file(_ r: Recorder) {
    let n = NSURL(fileURLWithPath: "/nashi/a b", isDirectory: false)
    r.record("description", n.description)
}
