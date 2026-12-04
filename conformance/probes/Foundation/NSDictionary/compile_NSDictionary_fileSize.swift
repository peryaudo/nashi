// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileSize(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileSize(_ r: Recorder) {
    let f: (NSDictionary) -> () -> UInt64 = NSDictionary.fileSize
    _ = f
    r.record("compiled", true)
}
