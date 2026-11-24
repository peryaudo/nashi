// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_non_ascii(_ r: Recorder) {
    let u = "/nashi/caf\u{E9}".withCString { URL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
