// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hasDirectoryPath_from_fileURLWithPath_is_directory(_ r: Recorder) {
    let u = URL(fileURLWithPath: "/probe/dir", isDirectory: true)
    r.record("value", u.hasDirectoryPath)
}
