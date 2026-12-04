// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.filePosixPermissions(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_filePosixPermissions(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Int = NSDictionary.filePosixPermissions
    _ = f
    r.record("compiled", true)
}
