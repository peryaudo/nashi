// SPDX-License-Identifier: Apache-2.0
// K6: the inherited init() of NSURL builds.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k6_init_builds(_ r: Recorder) {
    let f: () -> NSURL = NSURL.init
    _ = f
    r.record("compiled", true)
}
