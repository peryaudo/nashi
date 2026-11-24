// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_reserved_punctuation(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a:b@c&d=e+f,g$h!i*j'k(l)m", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
