// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ViewCore_sequoia_heron_cataract(_ r: Recorder) {
    let proposals = [
        CGSize(width: 80.125, height: 40.125),
        CGSize(width: 80.375, height: 40.375),
        CGSize(width: 80.625, height: 40.625),
        CGSize(width: 103.0 / 3, height: 157.0 / 3),
        CGSize(width: 20.125, height: 7.875)
    ]
    for count in [2, 4, 6] {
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
