// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_SearchPathDomainMask_systemDomainMask(_ r: Recorder) {
    func value() -> FileManager.SearchPathDomainMask { FileManager.SearchPathDomainMask.systemDomainMask }
    r.record("compiled", true)
}
