// SPDX-License-Identifier: Apache-2.0
// The bound on the passes only layouts ask for (docs/spec/SwiftUI/ScrollContainers.md), built with
// Sources/SwiftUI/LayoutRounds.swift.
import Foundation

@main struct ScrollRounds {
    static func main() {
        let frame = CGRect(x: 0, y: 0, width: 200, height: 400)
        var rounds = LayoutRounds()
        func pass(_ frame: CGRect) {
            rounds.noteLayout(of: "ScrollView<Probe>", because: "its content size changed")
            rounds.endPass(frame: frame)
        }
        pass(frame)
        // A change of state, input or size starts the count again, and so does a pass no layout asks after.
        for _ in 0..<3 {
            for _ in 0..<15 { pass(frame) }
            rounds.noteChange()
            pass(frame)
            for _ in 0..<15 { pass(frame) }
            pass(frame.insetBy(dx: 0, dy: 1))
            pass(frame)
            for _ in 0..<15 { pass(frame) }
            rounds.endPass(frame: frame)
        }
        for _ in 0..<15 { pass(frame) }
        print("at rest")
        fflush(nil)
        pass(frame)
        print("went on")
    }
}
