// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Color_adder_near_quarry(_ r: Recorder) {
    let host = UIHostingController(rootView: Color.teal.opacity(0.5))
    for (index, proposal) in [CGSize(width: 37, height: 213), CGSize(width: 1000, height: 1)].enumerated() {
        let size = host.sizeThatFits(in: proposal)
        r.record(String(index), [Double(size.width), Double(size.height)])
    }
}
