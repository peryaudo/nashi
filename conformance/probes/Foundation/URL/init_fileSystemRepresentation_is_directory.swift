// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_is_directory(_ r: Recorder) {
    let u = "/nashi/dir".withCString { URL(fileURLWithFileSystemRepresentation: $0, isDirectory: true, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
