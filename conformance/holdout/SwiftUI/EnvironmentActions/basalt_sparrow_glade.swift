// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
}

@MainActor
func probe_SwiftUI_EnvironmentActions_basalt_sparrow_glade(_ r: Recorder) {
    let journal = Journal()
    let discard = OpenURLAction { url in
        journal.events.append("handler:" + url.absoluteString)
        return .discarded
    }
    guard let url = URL(string: "nashi-elsewhere://path/c") else { return }
    discard(url)
    discard(url)
    r.record("immediate", journal.events)
    ProbeRunLoop.run(for: 0.20)
    r.record("settled", journal.events)
}
