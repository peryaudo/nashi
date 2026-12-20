// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class TwoAppsDelegate: NSObject, UIApplicationDelegate {
    nonisolated(unsafe) static var constructions = 0
    override init() {
        Self.constructions += 1
        super.init()
    }
}

private struct TwoAppsApp: App {
    @UIApplicationDelegateAdaptor(TwoAppsDelegate.self) var delegate
    var body: some Scene { WindowGroup { EmptyView() } }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_two_apps(_ r: Recorder) {
    TwoAppsDelegate.constructions = 0
    let original = UIApplication.shared.delegate
    defer {
        UIApplication.shared.delegate = original
        TwoAppsDelegate.constructions = 0
    }
    let first = TwoAppsApp()
    let second = TwoAppsApp()
    r.record("afterInit", TwoAppsDelegate.constructions)
    let firstDelegate = first.delegate
    let secondDelegate = second.delegate
    r.record("afterReads", TwoAppsDelegate.constructions)
    r.record("sameObject", firstDelegate === secondDelegate)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
}
