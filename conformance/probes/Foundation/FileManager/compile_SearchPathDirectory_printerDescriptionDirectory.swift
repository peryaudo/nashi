// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_SearchPathDirectory_printerDescriptionDirectory(_ r: Recorder) {
    func value() -> FileManager.SearchPathDirectory { FileManager.SearchPathDirectory.printerDescriptionDirectory }
    r.record("compiled", true)
}
