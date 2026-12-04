// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileSize(), in another form than the public probe compile_NSDictionary_fileSize.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileSize_other(_ r: Recorder) {
    let f: (NSDictionary) -> UInt64 = { $0.fileSize() }
    _ = f
    r.record("compiled", true)
}
