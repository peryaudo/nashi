// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_url_forPublishingUbiquitousItemAt_expiration(_ r: Recorder) {
    let _: (FileManager) -> (URL, AutoreleasingUnsafeMutablePointer<NSDate?>?) throws -> URL = FileManager.url(forPublishingUbiquitousItemAt:expiration:)
    r.record("compiled", true)
}
