// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ForwardingSource: UIView {
    weak var destination: UIResponder?
    override var next: UIResponder? { destination }
}
private final class ForwardingSink: UIView {
    var expectedTouch: UITouch?
    var expectedEvent: UIEvent?
    var calls: [String] = []
    var counts: [Int] = []
    var matches: [Bool] = []
    var events: [Bool] = []
    private func note(_ phase: String, _ touches: Set<UITouch>, _ event: UIEvent?) {
        calls.append(phase)
        counts.append(touches.count)
        matches.append(touches.first === expectedTouch)
        events.append(event === expectedEvent)
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { note("began", touches, event) }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { note("moved", touches, event) }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { note("ended", touches, event) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { note("cancelled", touches, event) }
}

@MainActor
func probe_UIKit_TouchEvents_empty_payload_route_observations(_ r: Recorder) {
    let parent = ForwardingSink()
    let source = ForwardingSource()
    parent.addSubview(source)
    source.destination = parent
    let touch = UITouch()
    let event = UIEvent()
    let touches: Set<UITouch> = []
    parent.expectedTouch = touch
    parent.expectedEvent = event
    source.touchesBegan(touches, with: nil)
    source.touchesMoved(touches, with: event)
    source.touchesEnded(touches, with: event)
    source.touchesCancelled(touches, with: nil)
    r.record("calls", parent.calls)
    r.record("counts", parent.counts)
    r.record("touchMatches", parent.matches)
    r.record("eventMatches", parent.events)
}
