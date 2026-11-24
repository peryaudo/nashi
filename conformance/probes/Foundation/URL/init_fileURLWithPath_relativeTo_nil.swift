// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_relativeTo_nil(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi-probe-absent/x", relativeTo: nil)
    r.record("absoluteString", u.absoluteString)
}
