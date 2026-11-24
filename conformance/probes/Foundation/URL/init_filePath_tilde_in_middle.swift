// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_tilde_in_middle(_ r: Recorder) {
    let u = URL(filePath: "/nashi/~user/x", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
