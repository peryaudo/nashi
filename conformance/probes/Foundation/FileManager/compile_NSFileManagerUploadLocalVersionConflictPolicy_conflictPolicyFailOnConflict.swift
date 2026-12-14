// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_NSFileManagerUploadLocalVersionConflictPolicy_conflictPolicyFailOnConflict(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func value() -> NSFileManagerUploadLocalVersionConflictPolicy { NSFileManagerUploadLocalVersionConflictPolicy.conflictPolicyFailOnConflict }
        r.record("compiled", true)
    }
}
