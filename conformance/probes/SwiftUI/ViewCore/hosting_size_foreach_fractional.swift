// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_foreach_fractional(_ r: Recorder) {
    let proposals = [
        CGSize(width: 100.125, height: 50.125),
        CGSize(width: 100.375, height: 50.375),
        CGSize(width: 100.625, height: 50.625),
        CGSize(width: 101.0 / 3, height: 151.0 / 3),
        CGSize(width: 20.125, height: 7.875)
    ]
    for count in [1, 2, 3, 5] {
        let host = UIHostingController(rootView: ForEach(Array(0..<count), id: \.self) { _ in Color.clear })
        var sizes: [[Double]] = []
        for proposal in proposals {
            let size = host.sizeThatFits(in: proposal)
            sizes.append([Double(size.width), Double(size.height)])
        }
        r.record("count" + String(count), sizes)
        r.record("loaded" + String(count), host.isViewLoaded)
    }
}
