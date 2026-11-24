// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_is_directory(_ r: Recorder) {
    let u = URL(filePath: "/nashi/dir", directoryHint: .isDirectory)
    r.record("absoluteString", u.absoluteString)
}
