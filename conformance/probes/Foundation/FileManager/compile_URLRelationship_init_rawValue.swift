// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_URLRelationship_init_rawValue(_ r: Recorder) {
    let _: (Int) -> FileManager.URLRelationship? = FileManager.URLRelationship.init(rawValue:)
    r.record("compiled", true)
}
