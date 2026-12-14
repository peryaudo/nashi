// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_compile_conformances_UbiquityIdentityDidChangeMessage(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        func require<T: NotificationCenter.MainActorMessage & Sendable & SendableMetatype>(_: T.Type) -> Bool { true }
        r.record("conforms", require(FileManager.UbiquityIdentityDidChangeMessage.self))
    }
}
