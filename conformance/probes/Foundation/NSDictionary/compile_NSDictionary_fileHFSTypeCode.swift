// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileHFSTypeCode(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileHFSTypeCode(_ r: Recorder) {
    let f: (NSDictionary) -> () -> OSType = NSDictionary.fileHFSTypeCode
    _ = f
    r.record("compiled", true)
}
