// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_SearchPathDirectory_trashDirectory(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        func value() -> FileManager.SearchPathDirectory { FileManager.SearchPathDirectory.trashDirectory }
        r.record("compiled", true)
    }
}
