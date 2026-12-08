// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what dump writes, which goes through the mirror.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_mirror_dump(_ r: Recorder) {
    var s = ""
    dump(CGFloat(1.5), to: &s)
    r.record("dump", s)
}
