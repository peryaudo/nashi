// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_is_directory_other(_ r: Recorder) {
    let u = URL(filePath: "/probe/a", directoryHint: .isDirectory)
    r.record("absoluteString", u.absoluteString)
}
