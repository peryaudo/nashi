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
func probe_SwiftUI_ViewCore_hosting_size_custom_unbounded(_ r: Recorder) {
    let host = UIHostingController(rootView: Custom())
    let size = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
    r.record("size", [Double(size.width), Double(size.height)])
    r.record("loaded", host.isViewLoaded)
}
