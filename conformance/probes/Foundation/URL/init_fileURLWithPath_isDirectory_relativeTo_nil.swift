// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_relativeTo_nil(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi/x", isDirectory: true, relativeTo: nil)
    r.record("absoluteString", u.absoluteString)
}
