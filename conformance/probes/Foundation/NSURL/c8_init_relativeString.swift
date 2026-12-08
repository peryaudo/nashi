// SPDX-License-Identifier: Apache-2.0
// C8: relativeString of NSURL(). May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c8_init_relativeString(_ r: Recorder) {
    let n = NSURL()
    r.record("relativeString", n.relativeString)
}
