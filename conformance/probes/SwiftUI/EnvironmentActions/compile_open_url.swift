// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private func sendable<Value: Sendable & SendableMetatype>(_: Value.Type) {}

@MainActor
func probe_SwiftUI_EnvironmentActions_compile_open_url(_ r: Recorder) {
    sendable(OpenURLAction.self)
    sendable(OpenURLAction.Result.self)
    let make = { @MainActor () -> OpenURLAction in
        OpenURLAction(handler: { (url: URL) -> OpenURLAction.Result in .handled })
    }
    let results = { (url: URL) -> [OpenURLAction.Result] in
        [.handled, .discarded, .systemAction, .systemAction(url)]
    }
    let plain = { @MainActor (action: OpenURLAction, url: URL) in action(url) }
    let completed = { @MainActor (action: OpenURLAction, url: URL) in
        action(url, completion: { (accepted: Bool) in _ = accepted })
    }
    let environment = { @MainActor (values: inout EnvironmentValues, action: OpenURLAction) -> OpenURLAction in
        values.openURL = action
        return values.openURL
    }
    _ = (make, results, plain, completed, environment)
    r.record("compiles", true)
}
