// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_foreach_data_content(_ r: Recorder) {
    let views = ForEach([2, 4], id: \.self) { value in TupleView((Color.clear, Color.red)) }
    r.record("data", views.data)
    let host = UIHostingController(rootView: views.content(4))
    host.view.frame = CGRect(x: 0, y: 0, width: 100, height: 140)
    ProbeRunLoop.turn(4)
    r.snapshotCurrent("tree", host.view)
}
