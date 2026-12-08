// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_fileSystemRepresentation(_ r: Recorder) {
    let f: KeyPath<NSURL, UnsafePointer<CChar>> = \NSURL.fileSystemRepresentation
    _ = f
    r.record("compiled", true)
}
