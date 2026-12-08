// SPDX-License-Identifier: Apache-2.0
// T3: debugDescription of an NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_t3_debugDescription_file(_ r: Recorder) {
    let n = NSURL(fileURLWithPath: "/nashi/a b", isDirectory: false)
    r.record("debugDescription", n.debugDescription)
    r.record("sameAsDescription", n.debugDescription == n.description)
}
