// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_space(_ r: Recorder) {
    let u = "/nashi/my file".withCString { URL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
