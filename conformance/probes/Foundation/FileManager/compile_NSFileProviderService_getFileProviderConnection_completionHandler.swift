// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_NSFileProviderService_getFileProviderConnection_completionHandler(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        let _: (NSFileProviderService) -> (@escaping @Sendable (NSXPCConnection?, (any Error)?) -> Void) -> Void = NSFileProviderService.getFileProviderConnection(completionHandler:)
        r.record("compiled", true)
    }
}
