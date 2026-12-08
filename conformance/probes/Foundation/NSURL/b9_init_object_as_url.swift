// SPDX-License-Identifier: Apache-2.0
// B9: NSURL() bridged to URL. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b9_init_object_as_url(_ r: Recorder) {
    let n = NSURL()
    let u = n as URL
    r.record("relativeString", u.relativeString)
    r.record("absoluteString", u.absoluteString)
}
