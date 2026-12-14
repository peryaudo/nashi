// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_URLRelationship_contains(_ r: Recorder) {
    func value() -> FileManager.URLRelationship { FileManager.URLRelationship.contains }
    r.record("compiled", true)
}
