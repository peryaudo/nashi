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
func probe_UIKit_UIApplication_opaque_link_reply_arrives_once(_ r: Recorder) {
    let tally = ReplyTally()
    UIApplication.shared.open(URL(string: "zzz-unclaimed:payload")!) { accepted in
        tally.replies.append(accepted)
        tally.onMain.append(Thread.isMainThread)
    }
    r.record("immediate", tally.replies.count)
    ProbeRunLoop.run(until: { !tally.replies.isEmpty }, timeout: 0.6)
    ProbeRunLoop.run(for: 0.2)
    r.record("replies", tally.replies)
    r.record("onMain", tally.onMain)
}
