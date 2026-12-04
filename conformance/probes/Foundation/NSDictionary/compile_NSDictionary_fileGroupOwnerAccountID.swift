// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileGroupOwnerAccountID(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileGroupOwnerAccountID(_ r: Recorder) {
    let f: (NSDictionary) -> () -> NSNumber? = NSDictionary.fileGroupOwnerAccountID
    _ = f
    r.record("compiled", true)
}
