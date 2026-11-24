// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_infer_trailing_double_dot(_ r: Recorder) {
    let u = URL(filePath: "/nashi/dir/..", directoryHint: .inferFromPath)
    r.record("absoluteString", u.absoluteString)
}
