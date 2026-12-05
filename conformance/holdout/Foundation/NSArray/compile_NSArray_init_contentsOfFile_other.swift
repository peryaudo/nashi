// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(contentsOfFile:), in another form than the public probe compile_NSArray_init_contentsOfFile.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_contentsOfFile_other(_ r: Recorder) {
    let f: (String) -> NSArray? = { NSArray(contentsOfFile: $0) }
    _ = f
    r.record("compiled", true)
}
