// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_check_file_system_root(_ r: Recorder) {
    let u = URL(filePath: "/", directoryHint: .checkFileSystem)
    r.record("absoluteString", u.absoluteString)
}
