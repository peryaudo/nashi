// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_hosting_size_group_unbounded(_ r: Recorder) {
    let host = UIHostingController(rootView: Group { Color.red; Color.clear; Color(UIColor.blue) })
    let size = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
    r.record("size", [Double(size.width), Double(size.height)])
    r.record("loaded", host.isViewLoaded)
}
