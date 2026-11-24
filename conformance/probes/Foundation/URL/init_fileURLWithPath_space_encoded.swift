// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_space_encoded(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi-probe-absent/my file")
    r.record("absoluteString", u.absoluteString)
}
