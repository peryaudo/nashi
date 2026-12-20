// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_hosting_unbounded_proposal(_ r: Recorder) {
    let color = UIHostingController(rootView: Color.red)
    let empty = UIHostingController(rootView: EmptyView())
    let proposal = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
    let first = color.sizeThatFits(in: proposal)
    let second = empty.sizeThatFits(in: proposal)
    r.record("color", [Double(first.width), Double(first.height)])
    r.record("empty", [Double(second.width), Double(second.height)])
}
