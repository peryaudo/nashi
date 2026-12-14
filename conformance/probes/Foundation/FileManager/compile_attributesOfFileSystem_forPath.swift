// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_attributesOfFileSystem_forPath(_ r: Recorder) {
    let _: (FileManager) -> (String) throws -> [FileAttributeKey: Any] = FileManager.attributesOfFileSystem(forPath:)
    r.record("compiled", true)
}
