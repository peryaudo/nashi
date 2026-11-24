// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_dot_segments_kept(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a/../b/./c", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
