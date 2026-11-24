// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_dictionary_key(_ r: Recorder) {
    let table: [URL.DirectoryHint: String] = [.isDirectory: "d", .notDirectory: "f"]
    r.record("count", table.count)
    r.record("isDirectory", table[.isDirectory])
    r.record("checkFileSystem", table[.checkFileSystem])
}
