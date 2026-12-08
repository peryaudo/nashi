// SPDX-License-Identifier: Apache-2.0
// C8: path of NSURL(). May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c8_init_path(_ r: Recorder) {
    let n = NSURL()
    r.record("path", n.path)
}
