// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_filePath_relative_without_base(_ r: Recorder) {
    let u = URL(filePath: "sub/file.txt", directoryHint: .notDirectory)
    r.record("relativeString", u.relativeString)
    r.record("hasBase", u.baseURL != nil)
    r.record("relativePath", u.relativePath)
}
