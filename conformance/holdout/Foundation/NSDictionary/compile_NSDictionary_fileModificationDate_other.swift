// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileModificationDate(), in another form than the public probe compile_NSDictionary_fileModificationDate.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileModificationDate_other(_ r: Recorder) {
    let f: (NSDictionary) -> Date? = { $0.fileModificationDate() }
    _ = f
    r.record("compiled", true)
}
