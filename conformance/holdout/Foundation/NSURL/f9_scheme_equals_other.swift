// SPDX-License-Identifier: Apache-2.0
// F9: the scheme of a file URL against NSURLFileScheme.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f9_scheme_equals_other(_ r: Recorder) {
    let n = NSURL(fileURLWithPath: "/probe/b", isDirectory: false)
    r.record("scheme", n.scheme)
    r.record("equal", n.scheme == NSURLFileScheme)
}
