// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_scheme_and_host(_ r: Recorder) {
    let u = URL(filePath: "/nashi/x", directoryHint: .notDirectory)
    r.record("scheme", u.scheme)
    r.record("host", u.host(percentEncoded: false))
    r.record("isFileURL", u.isFileURL)
    r.record("hasBase", u.baseURL != nil)
}
