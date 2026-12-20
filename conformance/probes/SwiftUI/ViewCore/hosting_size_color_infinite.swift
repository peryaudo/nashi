// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_color_infinite(_ r: Recorder) {
    let host = UIHostingController(rootView: Color.red)
    let proposal = CGSize(width: CGFloat.infinity, height: CGFloat.infinity)
    let result = host.sizeThatFits(in: proposal)
    r.record("size", [Double(result.width), Double(result.height)])
    r.record("loaded", host.isViewLoaded)
}
