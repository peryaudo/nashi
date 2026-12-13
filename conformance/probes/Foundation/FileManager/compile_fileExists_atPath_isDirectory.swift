// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_fileExists_atPath_isDirectory(_ r: Recorder) {
    let f: (FileManager) -> (String, UnsafeMutablePointer<ObjCBool>?) -> Bool = FileManager.fileExists(atPath:isDirectory:)
    _ = f
    r.record("compiled", true)
}
