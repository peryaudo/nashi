// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_empty_unbounded_height(_ r: Recorder) {
    let host = UIHostingController(rootView: EmptyView())
    let proposal = CGSize(width: 100, height: CGFloat.infinity)
    let result = host.sizeThatFits(in: proposal)
    r.record("size", [Double(result.width), Double(result.height)])
    r.record("loaded", host.isViewLoaded)
}
