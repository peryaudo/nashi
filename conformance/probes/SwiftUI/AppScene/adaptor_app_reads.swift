// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class AppReadDelegate: NSObject, UIApplicationDelegate {
    nonisolated(unsafe) static var constructions = 0
    override init() {
        Self.constructions += 1
        super.init()
    }
}

@MainActor
private struct AdaptorReadApp: App {
    @UIApplicationDelegateAdaptor(AppReadDelegate.self) var delegate
    static var atInit: AppReadDelegate?
    static var atBody: AppReadDelegate?

    init() { Self.atInit = delegate }
    var body: WindowGroup<EmptyView> {
        Self.atBody = delegate
        return WindowGroup { EmptyView() }
    }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_app_reads(_ r: Recorder) {
    AppReadDelegate.constructions = 0
    let original = UIApplication.shared.delegate
    defer {
        UIApplication.shared.delegate = original
        AdaptorReadApp.atInit = nil
        AdaptorReadApp.atBody = nil
        AppReadDelegate.constructions = 0
    }
    let app = AdaptorReadApp()
    let afterInit = AppReadDelegate.constructions
    let group = app.body
    r.record("constructions", [afterInit, AppReadDelegate.constructions])
    r.record("sameObject", AdaptorReadApp.atInit === AdaptorReadApp.atBody)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
    withExtendedLifetime(group) {}
}
