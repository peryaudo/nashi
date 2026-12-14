// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_url_for_in_appropriateFor_create(_ r: Recorder) {
    let _: (FileManager) -> (FileManager.SearchPathDirectory, FileManager.SearchPathDomainMask, URL?, Bool) throws -> URL = FileManager.url(for:in:appropriateFor:create:)
    r.record("compiled", true)
}
