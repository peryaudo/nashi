// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileGroupOwnerAccountName(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileGroupOwnerAccountName(_ r: Recorder) {
    let f: (NSDictionary) -> () -> String? = NSDictionary.fileGroupOwnerAccountName
    _ = f
    r.record("compiled", true)
}
