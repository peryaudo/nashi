// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_plain(_ r: Recorder) {
    let u = "/nashi/file.txt".withCString { URL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
