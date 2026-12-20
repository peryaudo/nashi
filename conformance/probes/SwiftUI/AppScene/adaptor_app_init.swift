// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class AppInitDelegate: NSObject, UIApplicationDelegate {
    nonisolated(unsafe) static var constructions = 0
    override init() {
        Self.constructions += 1
        super.init()
    }
}

private struct AdaptorInitApp: App {
    @UIApplicationDelegateAdaptor(AppInitDelegate.self) var delegate
    var body: some Scene { WindowGroup { Color.clear } }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_app_init(_ r: Recorder) {
    let original = UIApplication.shared.delegate
    AppInitDelegate.constructions = 0
    defer {
        UIApplication.shared.delegate = original
        AppInitDelegate.constructions = 0
    }
    let app = AdaptorInitApp()
    r.record("constructions", AppInitDelegate.constructions)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
    withExtendedLifetime(app) {}
}
