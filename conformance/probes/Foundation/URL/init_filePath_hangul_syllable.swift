// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_hangul_syllable(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a\u{AC00}b")
    r.record("absoluteString", u.absoluteString)
}
