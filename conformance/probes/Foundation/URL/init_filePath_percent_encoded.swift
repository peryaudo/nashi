// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_percent_encoded(_ r: Recorder) {
    let u = URL(filePath: "/nashi/100%.txt", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
