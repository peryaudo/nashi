// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_non_ascii_decomposed(_ r: Recorder) {
    let u = URL(filePath: "/nashi/cafe\u{301}.txt", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
