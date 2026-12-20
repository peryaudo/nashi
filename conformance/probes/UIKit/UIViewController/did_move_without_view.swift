// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private final class Child: UIViewController {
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
func probe_UIKit_UIViewController_did_move_without_view(_ r: Recorder) {
    let container = UIViewController()
    let child = Child()
    container.addChild(child)
    r.record("before", child.events)
    child.didMove(toParent: container)
    r.record("after", child.events)
    r.record("contained", child.parent === container && container.children.first === child)
    r.record("loaded", [container.isViewLoaded, child.isViewLoaded])
}
