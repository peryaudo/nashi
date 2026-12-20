// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_plum_breeze_quill(_ r: Recorder) {
    let color = UIHostingController(rootView: Color.red)
    let empty = UIHostingController(rootView: EmptyView())
    r.record("loadedBefore", [color.isViewLoaded, empty.isViewLoaded])
    for (index, proposal) in [CGSize(width: 80, height: 30), .zero, CGSize(width: 275, height: 430)].enumerated() {
        let a = color.sizeThatFits(in: proposal)
        let b = empty.sizeThatFits(in: proposal)
        r.record("color" + String(index), [Double(a.width), Double(a.height)], as: .geometry)
        r.record("empty" + String(index), [Double(b.width), Double(b.height)], as: .geometry)
        r.record("loaded" + String(index), [color.isViewLoaded, empty.isViewLoaded])
    }
}
