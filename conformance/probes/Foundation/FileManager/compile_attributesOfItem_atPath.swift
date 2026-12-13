// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_attributesOfItem_atPath(_ r: Recorder) {
    let f: (FileManager) -> (String) throws -> [FileAttributeKey: Any] = FileManager.attributesOfItem(atPath:)
    _ = f
    r.record("compiled", true)
}
