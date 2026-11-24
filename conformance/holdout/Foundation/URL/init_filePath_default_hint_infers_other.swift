// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_default_hint_infers_other(_ r: Recorder) {
    let u = URL(filePath: "/probe/file")
    r.record("absoluteString", u.absoluteString)
    r.record("hasDirectoryPath", u.hasDirectoryPath)
}
