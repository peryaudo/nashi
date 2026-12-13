// SPDX-License-Identifier: Apache-2.0
// K12: the directory URL built from NSTemporaryDirectory() against FileManager's temporaryDirectory (N22).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k12_temporary_directory_url_equal(_ r: Recorder) {
    let p = NSTemporaryDirectory()
    let fm = FileManager.default.temporaryDirectory
    let u = URL(fileURLWithPath: p, isDirectory: true)
    r.record("url_equal", u == fm)
    r.record("path_equal", u.path == fm.path)
    r.record("url_has_trailing_slash", fm.absoluteString.hasSuffix("/"))
}
