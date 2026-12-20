// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class DuplicateInitDelegate: NSObject, UIApplicationDelegate {}

private struct DuplicateInitApp: App {
    @UIApplicationDelegateAdaptor(DuplicateInitDelegate.self) var first
    @UIApplicationDelegateAdaptor(DuplicateInitDelegate.self) var second
    var body: some Scene { WindowGroup { Color.clear } }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_duplicate_init(_ r: Recorder) {
    let original = UIApplication.shared.delegate
    defer { UIApplication.shared.delegate = original }
    let app = DuplicateInitApp()
    r.record("initialized", true)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
    withExtendedLifetime(app) {}
}
