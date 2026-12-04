// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileCreationDate(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileCreationDate(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Date? = NSDictionary.fileCreationDate
    _ = f
    r.record("compiled", true)
}
