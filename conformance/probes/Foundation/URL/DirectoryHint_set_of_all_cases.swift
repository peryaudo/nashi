// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_set_of_all_cases(_ r: Recorder) {
    let all: Set<URL.DirectoryHint> = [.isDirectory, .notDirectory, .checkFileSystem, .inferFromPath, .isDirectory]
    r.record("count", all.count)
    r.record("containsInfer", all.contains(.inferFromPath))
}
