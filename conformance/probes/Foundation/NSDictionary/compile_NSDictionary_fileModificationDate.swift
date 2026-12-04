// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileModificationDate(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileModificationDate(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Date? = NSDictionary.fileModificationDate
    _ = f
    r.record("compiled", true)
}
