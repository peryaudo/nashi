// SPDX-License-Identifier: Apache-2.0
// Compile probe for the declaration recorded in api-docs.
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenterMessages_compile_BaseMessageIdentifier(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: NotificationCenter.BaseMessageIdentifier<Int>.Type = NotificationCenter.BaseMessageIdentifier<Int>.self
        r.record("compiled", true)
    }
}
