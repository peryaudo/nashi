// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class FirstLocalDelegate: NSObject, UIApplicationDelegate {}
private final class SecondLocalDelegate: NSObject, UIApplicationDelegate {}

private struct DistinctAdaptorApp: App {
    @UIApplicationDelegateAdaptor(FirstLocalDelegate.self) var first
    @UIApplicationDelegateAdaptor(SecondLocalDelegate.self) var second
    var body: some Scene { WindowGroup { EmptyView() } }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_distinct_classes(_ r: Recorder) {
    let original = UIApplication.shared.delegate
    defer { UIApplication.shared.delegate = original }
    let app = DistinctAdaptorApp()
    r.record("initialized", true)
    let delegate = app.second
    r.record("secondType", type(of: delegate) == SecondLocalDelegate.self)
    r.record("sameObject", delegate === app.second)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
}
