// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class LocalReadDelegate: NSObject, UIApplicationDelegate {
    nonisolated(unsafe) static var constructions = 0
    override init() {
        Self.constructions += 1
        super.init()
    }
}

@MainActor
func probe_SwiftUI_AppScene_adaptor_local_reads(_ r: Recorder) {
    LocalReadDelegate.constructions = 0
    let original = UIApplication.shared.delegate
    defer {
        UIApplication.shared.delegate = original
        LocalReadDelegate.constructions = 0
    }
    let adaptor = UIApplicationDelegateAdaptor(LocalReadDelegate.self)
    let afterInit = LocalReadDelegate.constructions
    let first = adaptor.wrappedValue
    let afterFirst = LocalReadDelegate.constructions
    let second = adaptor.wrappedValue
    r.record("constructions", [afterInit, afterFirst, LocalReadDelegate.constructions])
    r.record("sameObject", first === second)
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
}
