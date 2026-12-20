// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private final class Participant: UIViewController {
    var events: [String] = []
    override func willMove(toParent parent: UIViewController?) {
        super.willMove(toParent: parent)
        events.append("will")
    }
    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        events.append("did")
    }
}

@MainActor
func probe_UIKit_UIViewController_opal_trellis_meeting(_ r: Recorder) {
    let container = UIViewController()
    let sibling = UIViewController()
    container.addChild(sibling)
    sibling.didMove(toParent: container)
    let participant = Participant()
    container.addChild(participant)
    r.record("before", participant.events)
    participant.didMove(toParent: container)
    r.record("after", participant.events)
    r.record("contained", participant.parent === container && container.children.last === participant)
    r.record("loaded", [container.isViewLoaded, participant.isViewLoaded])
}
