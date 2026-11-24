// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_absent_path(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi-probe-absent/file.txt")
    r.record("absoluteString", u.absoluteString)
}
