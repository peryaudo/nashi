// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_type_NSFileProviderServiceName(_ r: Recorder) {
    let _: NSFileProviderServiceName.Type = NSFileProviderServiceName.self
    r.record("compiled", true)
}
