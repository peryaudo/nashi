// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_hosting_size_empty_negative_infinity_both(_ r: Recorder) {
    let host = UIHostingController(rootView: EmptyView())
    let size = host.sizeThatFits(in: CGSize(width: -CGFloat.infinity, height: -CGFloat.infinity))
    r.record("size", [Double(size.width), Double(size.height)])
    r.record("loaded", host.isViewLoaded)
}
