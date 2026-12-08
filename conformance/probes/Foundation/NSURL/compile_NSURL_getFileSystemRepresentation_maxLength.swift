// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_getFileSystemRepresentation_maxLength(_ r: Recorder) {
    let f: (NSURL) -> (UnsafeMutablePointer<CChar>, Int) -> Bool = NSURL.getFileSystemRepresentation(_:maxLength:)
    _ = f
    r.record("compiled", true)
}
