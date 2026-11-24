// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_non_ascii(_ r: Recorder) {
    let u = URL(filePath: "/nashi/caf\u{E9}.txt", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
