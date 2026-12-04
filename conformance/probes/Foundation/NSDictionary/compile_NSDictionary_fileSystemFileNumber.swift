// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileSystemFileNumber(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileSystemFileNumber(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Int = NSDictionary.fileSystemFileNumber
    _ = f
    r.record("compiled", true)
}
