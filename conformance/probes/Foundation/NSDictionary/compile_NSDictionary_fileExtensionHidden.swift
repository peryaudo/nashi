// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.fileExtensionHidden(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_fileExtensionHidden(_ r: Recorder) {
    let f: (NSDictionary) -> () -> Bool = NSDictionary.fileExtensionHidden
    _ = f
    r.record("compiled", true)
}
