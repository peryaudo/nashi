// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_setUbiquitous_itemAt_destinationURL(_ r: Recorder) {
    let _: (FileManager) -> (Bool, URL, URL) throws -> Void = FileManager.setUbiquitous(_:itemAt:destinationURL:)
    r.record("compiled", true)
}
