// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.filePosixPermissions(), in another form than the public probe compile_NSDictionary_filePosixPermissions.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_filePosixPermissions_other(_ r: Recorder) {
    let f: (NSDictionary) -> Int = { $0.filePosixPermissions() }
    _ = f
    r.record("compiled", true)
}
