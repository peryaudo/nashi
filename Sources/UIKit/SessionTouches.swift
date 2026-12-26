// SPDX-License-Identifier: Apache-2.0

// The fingers and keys of live clients (docs/spec/NashiHost/SessionRequests.md, "Live stream").
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
internal let sessionTouches = SessionTouches()

/// The fingers that are down are one multi-finger sequence with one event, as on one screen.
@MainActor
internal final class SessionTouches {
    /// The finger of the requests 22 and 23; live clients are numbered from 1.
    static let requested = SessionFinger(client: 0, number: 0)
    private var fingers: [SessionFinger: UITouch] = [:] {
        // The settled clock runs while the app has a finger of a live client.
        didSet { SessionClock.shared?.fingerIsDown(!fingers.isEmpty) }
    }
    private var sequence: UIEvent?
    /// Each client's clock as laid on the session's when its first timed finger came down, and the latest time given.
    private var clocks: [Int: (offset: TimeInterval, latest: TimeInterval)] = [:]

    func deliver(_ input: SessionInput) {
        let application = UIApplication.shared
        switch input {
        case .key(down: true, _), .touch(_, .ended, _, _, _), .touch(_, .cancelled, _, _, _):
            SessionClock.shared?.openWindow()
        default:
            break
        }
        switch input {
        case let .key(down, key):
            guard down, !application.isAway, let target = focusedInput() else { return }
            switch key {
            case .text(let text): _ = deliverSessionText(text, to: target)
            case .deleteBackward: target.deleteBackward()
            }
        case let .touch(finger, phase, x, y, sent):
            let point = CGPoint(x: x, y: y)
            let time = time(sent, of: finger.client)
            if phase == .began {
                // A finger that is down already stays where it is.
                if !application.isAway && fingers[finger] == nil { begin(finger, at: point, time: time) }
            } else {
                update(finger, phase, at: point, time: time)
            }
        }
    }

    // A client's times keep their differences, however late the app reads them; one without a time happens now.
    private func time(_ sent: Double?, of client: Int) -> TimeInterval {
        let now = ProcessInfo.processInfo.systemUptime
        guard let sent else { return now }
        let clock = clocks[client] ?? (offset: now - sent, latest: now)
        let time = max(clock.latest, clock.offset + sent)
        clocks[client] = (clock.offset, time)
        return time
    }

    private func begin(_ finger: SessionFinger, at point: CGPoint, time: TimeInterval) {
        guard let key = UIWindow.keyWindow else { return }
        key.layoutIfNeeded()
        guard key.screen.bounds.contains(point) else { return }
        let touch = UITouch()
        touch.count = 1
        touch.time = time
        let event = sequence ?? UIEvent()
        prepare(event, for: touch)
        if !UIWindow.receiver(of: point, for: touch, with: event) {
            touch.position = CGPoint(x: point.x - key.frame.minX, y: point.y - key.frame.minY)
            touch.hitWindow = key
        }
        touch.start = touch.position
        touch.window?.beginTouch(touch, with: event)
        // A view that takes one finger at a time takes no second one.
        guard touch.view != nil else { return }
        fingers[finger] = touch
        sequence = event
        UIApplication.shared.sendEvent(event)
    }

    private func update(_ finger: SessionFinger, _ phase: SessionTouchPhase, at point: CGPoint, time: TimeInterval) {
        guard let touch = fingers[finger], let event = sequence, let window = touch.window else {
            fingers[finger] = nil
            return
        }
        let local = CGPoint(x: point.x - window.frame.minX, y: point.y - window.frame.minY)
        let moved = local != touch.position
        if phase == .moved && !moved { return }
        if moved { touch.move(to: local) }
        touch.time = max(touch.time, time)
        switch phase {
        case .moved: touch.currentPhase = .moved
        case .ended: touch.currentPhase = .ended
        case .cancelled: touch.currentPhase = .cancelled
        case .began: preconditionFailure("a finger that is down came down again")
        }
        // The app's code may send further input; the finger is gone before it runs.
        if phase != .moved {
            fingers[finger] = nil
            if fingers.isEmpty { sequence = nil }
        }
        prepare(event, for: touch)
        UIApplication.shared.sendEvent(event)
    }

    private func prepare(_ event: UIEvent, for touch: UITouch) {
        event.others = fingers.sorted { ($0.key.client, $0.key.number) < ($1.key.client, $1.key.number) }
            .map(\.value).filter { $0 !== touch }
        for other in event.others { other.currentPhase = .stationary }
        event.touch = touch
    }
}
