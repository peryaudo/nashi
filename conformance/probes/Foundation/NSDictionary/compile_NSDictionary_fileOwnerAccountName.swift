// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileOwnerAccountName(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileOwnerAccountName(_ r: Recorder) {
    let f: (NSDictionary) -> () -> String? = NSDictionary.fileOwnerAccountName
    _ = f
    r.record("compiled", true)
}
