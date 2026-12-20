// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class LocalInitDelegate: NSObject, UIApplicationDelegate {
    nonisolated(unsafe) static var constructions = 0
    override init() {
        Self.constructions += 1
        super.init()
    }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_local_init(_ r: Recorder) {
    LocalInitDelegate.constructions = 0
    let original = UIApplication.shared.delegate
    defer {
        UIApplication.shared.delegate = original
        LocalInitDelegate.constructions = 0
    }
    let adaptor = UIApplicationDelegateAdaptor(LocalInitDelegate.self)
    r.record("constructions", LocalInitDelegate.constructions)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
    withExtendedLifetime(adaptor) {}
}
