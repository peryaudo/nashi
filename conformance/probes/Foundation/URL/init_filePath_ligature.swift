// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_ligature(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a\u{FB01}b")
    r.record("absoluteString", u.absoluteString)
}
