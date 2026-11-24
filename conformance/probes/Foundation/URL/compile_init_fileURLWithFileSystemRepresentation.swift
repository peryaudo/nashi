// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_fileURLWithFileSystemRepresentation(_ r: Recorder) {
    let reference: (UnsafePointer<Int8>, Bool, URL?) -> URL = URL.init(fileURLWithFileSystemRepresentation:isDirectory:relativeTo:)
    _ = reference
    r.record("compiled", true)
}
