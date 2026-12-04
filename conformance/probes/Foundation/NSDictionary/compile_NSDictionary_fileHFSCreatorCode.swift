// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileHFSCreatorCode(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileHFSCreatorCode(_ r: Recorder) {
    let f: (NSDictionary) -> () -> OSType = NSDictionary.fileHFSCreatorCode
    _ = f
    r.record("compiled", true)
}
