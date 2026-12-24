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
    private var fingers: [SessionFinger: UITouch] = [:]
    private var sequence: UIEvent?

    func deliver(_ input: SessionInput) {
        let application = UIApplication.shared
        switch input {
        case let .key(down, key):
            guard down, !application.isAway, let target = focusedInput() else { return }
            switch key {
            case .text(let text): _ = deliverSessionText(text, to: target)
            case .deleteBackward: target.deleteBackward()
            }
        case let .touch(finger, phase, x, y):
            let point = CGPoint(x: x, y: y)
            if phase == .began {
                if !application.isAway { begin(finger, at: point) }
            } else {
                update(finger, phase, at: point)
            }
        }
    }

    private func begin(_ finger: SessionFinger, at point: CGPoint) {
        guard let key = UIWindow.keyWindow else { return }
        key.layoutIfNeeded()
        guard key.screen.bounds.contains(point) else { return }
        let touch = UITouch()
        touch.count = 1
        touch.time = ProcessInfo.processInfo.systemUptime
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

    private func update(_ finger: SessionFinger, _ phase: SessionTouchPhase, at point: CGPoint) {
        guard let touch = fingers[finger], let event = sequence, let window = touch.window else {
            fingers[finger] = nil
            return
        }
        let local = CGPoint(x: point.x - window.frame.minX, y: point.y - window.frame.minY)
        let moved = local != touch.position
        if phase == .moved && !moved { return }
        if moved { touch.move(to: local) }
        touch.time = ProcessInfo.processInfo.systemUptime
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
