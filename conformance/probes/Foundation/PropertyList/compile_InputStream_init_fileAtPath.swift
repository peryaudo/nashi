// SPDX-License-Identifier: Apache-2.0
// Compile probe of InputStream.init(fileAtPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_InputStream_init_fileAtPath(_ r: Recorder) {
    let f: (String) -> InputStream? = InputStream.init(fileAtPath:)
    _ = f
    r.record("compiled", true)
}
