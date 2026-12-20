// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class DuplicateDelegate: NSObject, UIApplicationDelegate {}

private struct DuplicateAdaptorApp: App {
    @UIApplicationDelegateAdaptor(DuplicateDelegate.self) var first
    @UIApplicationDelegateAdaptor(DuplicateDelegate.self) var second
    var body: some Scene { WindowGroup { EmptyView() } }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_duplicate_class(_ r: Recorder) {
    let original = UIApplication.shared.delegate
    defer { UIApplication.shared.delegate = original }
    let app = DuplicateAdaptorApp()
    r.record("initialized", true)
    r.record("sameObject", app.first === app.second)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
}
