// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_empty_true(_ r: Recorder) {
    let u = URL(fileURLWithPath: "", isDirectory: true)
    r.record("relativeString", u.relativeString)
    r.record("hasBase", u.baseURL != nil)
    r.record("relativePath", u.relativePath)
}
