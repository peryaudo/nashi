// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_NSFileProviderServiceName_init(_ r: Recorder) {
    let _: (String) -> NSFileProviderServiceName = NSFileProviderServiceName.init(_:)
    r.record("compiled", true)
}
