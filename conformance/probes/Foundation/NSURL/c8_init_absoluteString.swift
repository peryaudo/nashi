// SPDX-License-Identifier: Apache-2.0
// C8: absoluteString of NSURL(). May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c8_init_absoluteString(_ r: Recorder) {
    let n = NSURL()
    let a: String? = n.absoluteString
    r.record("isNil", a == nil)
    r.record("absoluteString", a)
}
