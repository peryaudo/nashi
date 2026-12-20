// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Custom: View {
    var body: some View {
        Color.red
        Color.clear
    }
}

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_custom_finite(_ r: Recorder) {
    let host = UIHostingController(rootView: Custom())
    for (index, proposal) in [CGSize(width: 100, height: 50), .zero, CGSize(width: 80, height: 120)].enumerated() {
        let size = host.sizeThatFits(in: proposal)
        r.record("size" + String(index), [Double(size.width), Double(size.height)], as: .geometry)
        r.record("loaded" + String(index), host.isViewLoaded)
    }
}
