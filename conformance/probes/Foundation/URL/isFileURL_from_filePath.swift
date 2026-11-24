// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_isFileURL_from_filePath(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a", directoryHint: .notDirectory)
    r.record("value", u.isFileURL)
}
