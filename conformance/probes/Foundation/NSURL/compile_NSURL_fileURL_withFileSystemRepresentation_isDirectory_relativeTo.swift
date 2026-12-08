// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_compile_NSURL_fileURL_withFileSystemRepresentation_isDirectory_relativeTo(_ r: Recorder) {
    let f: (UnsafePointer<CChar>, Bool, URL?) -> URL = NSURL.fileURL(withFileSystemRepresentation:isDirectory:relativeTo:)
    _ = f
    r.record("compiled", true)
}
