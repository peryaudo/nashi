// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Appearance_overlay_overload(_ r: Recorder) {
    func sameType<A, B>(_ first: A, _ second: B) -> Bool {
        ObjectIdentifier(type(of: first)) == ObjectIdentifier(type(of: second))
    }
    r.record("same", sameType(Color.red.overlay(Color(UIColor.blue)),
                              Color.red.overlay(Color(UIColor.blue), alignment: .center)))
}
