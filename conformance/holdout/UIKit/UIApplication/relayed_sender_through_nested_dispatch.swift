// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class SinkStage: NSObject {
    var expected: NSObject?
    var matches: [Bool] = []
    @objc func collect(_ sender: NSObject) { matches.append(sender === expected) }
}

private final class RelayStage: NSObject {
    var sink: SinkStage?
    var nestedResult: Bool?
    @MainActor @objc func forward(_ sender: NSObject) {
        nestedResult = UIApplication.shared.sendAction(#selector(SinkStage.collect(_:)), to: sink, from: sender, for: nil)
    }
}

@MainActor
func probe_UIKit_UIApplication_relayed_sender_through_nested_dispatch(_ r: Recorder) {
    let relay = RelayStage()
    let sink = SinkStage()
    relay.sink = sink
    let token = NSObject()
    sink.expected = token
    r.record("accepted", UIApplication.shared.sendAction(#selector(RelayStage.forward(_:)), to: relay, from: token, for: nil))
    r.record("nestedAccepted", relay.nestedResult)
    r.record("received", sink.matches)
}
