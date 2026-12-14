// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_NSFileProviderService_name(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        func name(of service: NSFileProviderService) -> NSFileProviderServiceName { service.name }
        r.record("compiled", true)
    }
}
