// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_url_forUbiquityContainerIdentifier(_ r: Recorder) {
    let _: (FileManager) -> (String?) -> URL? = FileManager.url(forUbiquityContainerIdentifier:)
    r.record("compiled", true)
}
