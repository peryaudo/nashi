// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_background_overload(_ r: Recorder) {
    func sameType<A, B>(_ first: A, _ second: B) -> Bool {
        ObjectIdentifier(type(of: first)) == ObjectIdentifier(type(of: second))
    }
    r.record("sameAsStyle", sameType(Color(UIColor.blue).background(Color.red), Color(UIColor.blue).background(Color.red, ignoresSafeAreaEdges: .all)))
    r.record("sameAsView", sameType(Color(UIColor.blue).background(Color.red), Color(UIColor.blue).background(Color.red, alignment: .center)))
}
