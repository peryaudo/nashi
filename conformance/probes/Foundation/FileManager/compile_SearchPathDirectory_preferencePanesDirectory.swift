// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_SearchPathDirectory_preferencePanesDirectory(_ r: Recorder) {
    func value() -> FileManager.SearchPathDirectory { FileManager.SearchPathDirectory.preferencePanesDirectory }
    r.record("compiled", true)
}
