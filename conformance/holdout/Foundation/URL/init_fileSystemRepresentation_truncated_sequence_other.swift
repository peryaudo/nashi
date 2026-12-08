// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileSystemRepresentation_truncated_sequence_other(_ r: Recorder) {
    let bytes: [Int8] = [47, 112, 114, 111, 98, 101, 47, 120, -29, -127, 121, 122, 0]
    let u = bytes.withUnsafeBufferPointer { URL(fileURLWithFileSystemRepresentation: $0.baseAddress!, isDirectory: false, relativeTo: nil) }
    r.record("absoluteString", u.absoluteString)
}
