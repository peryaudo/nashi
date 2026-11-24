// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_root(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/")
    r.record("absoluteString", u.absoluteString)
}
