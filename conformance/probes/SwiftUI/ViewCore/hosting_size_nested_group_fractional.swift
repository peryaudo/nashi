// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private final class Journal {
    var bodyCount = 0
}

private struct Custom: View {
    let journal: Journal
    let count: Int
    var body: some View {
        let _ = { journal.bodyCount += 1 }()
        Group {
            Color.clear
            Group {
                Color.red
                if count >= 3 { Color.clear }
                if count >= 4 { Color.red }
            }
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_hosting_size_nested_group_fractional(_ r: Recorder) {
    let proposals = [
        CGSize(width: 100.125, height: 50.125),
        CGSize(width: 100.375, height: 50.375),
        CGSize(width: 100.625, height: 50.625),
        CGSize(width: 101.0 / 3, height: 151.0 / 3),
        CGSize(width: 20.125, height: 7.875)
    ]
    for count in [2, 3, 4] {
        let journal = Journal()
        let host = UIHostingController(rootView: Custom(journal: journal, count: count))
        var sizes: [[Double]] = []
        var counts = [journal.bodyCount]
        var loaded = [host.isViewLoaded]
        for proposal in proposals {
            let size = host.sizeThatFits(in: proposal)
            sizes.append([Double(size.width), Double(size.height)])
            counts.append(journal.bodyCount)
            loaded.append(host.isViewLoaded)
        }
        r.record("sizes" + String(count), sizes)
        r.record("bodyCounts" + String(count), counts)
        r.record("loaded" + String(count), loaded)
    }
}
