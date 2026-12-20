// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class DistinctInitFirst: NSObject, UIApplicationDelegate {}
private final class DistinctInitSecond: NSObject, UIApplicationDelegate {}

private struct DistinctInitApp: App {
    @UIApplicationDelegateAdaptor(DistinctInitFirst.self) var first
    @UIApplicationDelegateAdaptor(DistinctInitSecond.self) var second
    var body: some Scene { WindowGroup { Color.clear } }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_distinct_init(_ r: Recorder) {
    let original = UIApplication.shared.delegate
    defer { UIApplication.shared.delegate = original }
    let app = DistinctInitApp()
    r.record("initialized", true)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
    withExtendedLifetime(app) {}
}
