// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_setAttributes_ofItemAtPath(_ r: Recorder) {
    let f: (FileManager) -> ([FileAttributeKey: Any], String) throws -> Void = FileManager.setAttributes(_:ofItemAtPath:)
    _ = f
    r.record("compiled", true)
}
