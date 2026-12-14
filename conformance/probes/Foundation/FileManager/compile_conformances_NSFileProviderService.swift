// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_NSFileProviderService(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        func require<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol>(_: T.Type) -> Bool { true }
        r.record("conforms", require(NSFileProviderService.self))
    }
}
