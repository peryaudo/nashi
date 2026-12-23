// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private final class ReplyTally {
    var replies: [Bool] = []
    var onMain: [Bool] = []
}

@MainActor
func probe_UIKit_UIApplication_awaited_request_carrying_option(_ r: Recorder) {
    let tally = ReplyTally()
    let task = Task { @MainActor in
        let accepted = await UIApplication.shared.open(URL(string: "zzz-unclaimed://await")!,
                                                       options: [.universalLinksOnly: false])
        tally.replies.append(accepted)
    }
    ProbeRunLoop.run(until: { !tally.replies.isEmpty }, timeout: 0.8)
    task.cancel()
    r.record("replies", tally.replies)
}
