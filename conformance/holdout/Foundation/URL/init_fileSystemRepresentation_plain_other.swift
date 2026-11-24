// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_plain_other(_ r: Recorder) {
    let u = "/probe/a/b".withCString { URL(fileURLWithFileSystemRepresentation: $0, isDirectory: false, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
