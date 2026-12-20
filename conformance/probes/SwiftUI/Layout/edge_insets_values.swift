// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_edge_insets_values(_ r: Recorder) {
    let zero = EdgeInsets()
    let insets = EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    r.record("default", [Double(zero.top), Double(zero.leading), Double(zero.bottom), Double(zero.trailing)])
    r.record("values", [Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)])
    r.record("equality", insets == EdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 5))
}
