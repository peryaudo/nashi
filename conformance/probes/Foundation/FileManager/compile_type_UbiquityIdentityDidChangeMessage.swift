// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for this entry.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_UbiquityIdentityDidChangeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: FileManager.UbiquityIdentityDidChangeMessage.Type = FileManager.UbiquityIdentityDidChangeMessage.self
    }
    r.record("compiled", true)
}
