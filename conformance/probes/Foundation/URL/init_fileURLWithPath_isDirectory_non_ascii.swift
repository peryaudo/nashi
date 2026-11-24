// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_non_ascii(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/nashi/caf\u{E9}", isDirectory: false)
    r.record("absoluteString", u.absoluteString)
}
