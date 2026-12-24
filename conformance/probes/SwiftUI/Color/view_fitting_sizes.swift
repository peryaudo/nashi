// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_view_fitting_sizes(_ r: Recorder) {
    let host = UIHostingController(rootView: Color(red: 0.2, green: 0.4, blue: 0.6))
    let proposals: [(String, CGSize)] = [
        ("small", CGSize(width: 100, height: 50)), ("zero", CGSize.zero),
        ("largest", CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude))
    ]
    for (name, proposal) in proposals {
        let size = host.sizeThatFits(in: proposal)
        r.record(name, [Double(size.width), Double(size.height)])
    }
}
