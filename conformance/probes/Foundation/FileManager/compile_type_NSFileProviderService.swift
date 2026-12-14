// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_NSFileProviderService(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        let _: NSFileProviderService.Type = NSFileProviderService.self
        r.record("compiled", true)
    }
}
