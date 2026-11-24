// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_not_directory_other(_ r: Recorder) {
    let u = URL(filePath: "/probe/a/b.bin", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
