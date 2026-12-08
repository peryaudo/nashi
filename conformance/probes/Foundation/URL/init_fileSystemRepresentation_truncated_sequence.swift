// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_truncated_sequence(_ r: Recorder) {
    let bytes: [Int8] = [47, 110, 97, 115, 104, 105, 47, -30, -126, 97, 0]
    let u = bytes.withUnsafeBufferPointer { URL(fileURLWithFileSystemRepresentation: $0.baseAddress!, isDirectory: false, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
