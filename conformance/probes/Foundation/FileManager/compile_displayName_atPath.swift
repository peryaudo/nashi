// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_displayName_atPath(_ r: Recorder) {
    let _: (FileManager) -> (String) -> String = FileManager.displayName(atPath:)
    r.record("compiled", true)
}
