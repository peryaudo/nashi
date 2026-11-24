// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_non_ascii_other(_ r: Recorder) {
    let u = URL(filePath: "/probe/\u{65E5}\u{672C}\u{8A9E}", directoryHint: .notDirectory)
    r.record("absoluteString", u.absoluteString)
}
