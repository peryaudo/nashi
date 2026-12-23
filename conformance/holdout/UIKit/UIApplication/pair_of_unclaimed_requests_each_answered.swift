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
func probe_UIKit_UIApplication_pair_of_unclaimed_requests_each_answered(_ r: Recorder) {
    let left = ReplyTally()
    let right = ReplyTally()
    UIApplication.shared.open(URL(string: "zzz-left://one")!) { left.replies.append($0) }
    UIApplication.shared.open(URL(string: "zzz-right://two")!) { right.replies.append($0) }
    ProbeRunLoop.run(until: { !left.replies.isEmpty && !right.replies.isEmpty }, timeout: 0.8)
    r.record("left", left.replies)
    r.record("right", right.replies)
}
