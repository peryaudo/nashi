// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileOwnerAccountID(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileOwnerAccountID(_ r: Recorder) {
    let f: (NSDictionary) -> () -> NSNumber? = NSDictionary.fileOwnerAccountID
    _ = f
    r.record("compiled", true)
}
