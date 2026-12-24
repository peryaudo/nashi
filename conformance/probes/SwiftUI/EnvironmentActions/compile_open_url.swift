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
    @MainActor func plain(_ action: OpenURLAction, _ url: URL) { action(url) }
    @MainActor func completed(_ action: OpenURLAction, _ url: URL) {
        action(url, completion: { (accepted: Bool) in _ = accepted })
    }
    @MainActor func environment(_ values: inout EnvironmentValues, _ action: OpenURLAction) -> OpenURLAction {
        values.openURL = action
        return values.openURL
    }
    _ = (make, results, plain, completed, environment)
    r.record("compiles", true)
}
