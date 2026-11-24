// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_brackets_and_other_ascii(_ r: Recorder) {
    let u = URL(filePath: "/nashi/[a]{b}|c^d`e\"f<g>h\\i", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
