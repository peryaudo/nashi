// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_containerURL_forSecurityApplicationGroupIdentifier(_ r: Recorder) {
    let _: (FileManager) -> (String) -> URL? = FileManager.containerURL(forSecurityApplicationGroupIdentifier:)
    r.record("compiled", true)
}
