// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

private final class CountedLocalDelegate: NSObject, UIApplicationDelegate {
    nonisolated(unsafe) static var constructions = 0
    override init() {
        Self.constructions += 1
        super.init()
    }
}

@MainActor
func probe_SwiftUI_AppScene_borrowed_identity_tally(_ r: Recorder) {
    CountedLocalDelegate.constructions = 0
    let original = UIApplication.shared.delegate
    defer {
        UIApplication.shared.delegate = original
        CountedLocalDelegate.constructions = 0
    }
    let adaptor = UIApplicationDelegateAdaptor<CountedLocalDelegate>()
    let initial = CountedLocalDelegate.constructions
    let first = adaptor.wrappedValue
    let afterFirst = CountedLocalDelegate.constructions
    let second = adaptor.wrappedValue
    let third = adaptor.wrappedValue
    r.record("counts", [initial, afterFirst, CountedLocalDelegate.constructions])
    r.record("identity", [first === second, first === third])
    r.record("hostUnchanged", UIApplication.shared.delegate === original)
}
