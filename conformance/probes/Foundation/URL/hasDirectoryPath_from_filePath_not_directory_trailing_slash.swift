// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hasDirectoryPath_from_filePath_not_directory_trailing_slash(_ r: Recorder) {
    let u = URL(filePath: "/nashi/dir/", directoryHint: .notDirectory)
    r.record("value", u.hasDirectoryPath)
}
