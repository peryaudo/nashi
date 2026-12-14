// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_NSFileManagerUploadLocalVersionConflictPolicy(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: NSFileManagerUploadLocalVersionConflictPolicy.Type = NSFileManagerUploadLocalVersionConflictPolicy.self
        r.record("compiled", true)
    }
}
