// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_ubiquityIdentityToken(_ r: Recorder) {
    let _: (FileManager) -> (any NSCoding & NSCopying & NSObjectProtocol)? = { $0.ubiquityIdentityToken }
    r.record("compiled", true)
}
