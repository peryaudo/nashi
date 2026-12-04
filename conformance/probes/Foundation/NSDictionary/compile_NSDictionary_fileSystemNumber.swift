// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileSystemNumber(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileSystemNumber(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Int = NSDictionary.fileSystemNumber
    _ = f
    r.record("compiled", true)
}
