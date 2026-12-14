// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_urls_for_in(_ r: Recorder) {
    let _: (FileManager) -> (FileManager.SearchPathDirectory, FileManager.SearchPathDomainMask) -> [URL] = FileManager.urls(for:in:)
    r.record("compiled", true)
}
