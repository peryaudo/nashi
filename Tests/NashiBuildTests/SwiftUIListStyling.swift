// SPDX-License-Identifier: Apache-2.0
// What a list's modifiers refuse, and the offset methods (docs/spec/SwiftUI/ListStyling.md).
import SwiftUI

@main @MainActor struct ListStyling {
    static func main() {
        // The Python test runs these one at a time: all but the first end the process.
        var values = [0, 1, 2]
        switch CommandLine.arguments.dropFirst().first {
        case "offsets":
            values.move(fromOffsets: [0], toOffset: 3)
            precondition(values == [1, 2, 0], "moved: \(values)")
            values.remove(atOffsets: [0, 2])
            precondition(values == [2], "removed: \(values)")
        case "move-offset": values.move(fromOffsets: [3], toOffset: 0)
        case "move-destination": values.move(fromOffsets: [0], toOffset: 4)
        case "remove-offset": values.remove(atOffsets: [3])
        case "inset-nan": _ = Text("a").listRowInsets(.leading, CGFloat.nan)
        case "insets-infinite": _ = Text("a").listRowInsets(EdgeInsets(top: .infinity, leading: 0, bottom: 0, trailing: 0))
        case "margin-infinite": _ = Text("a").contentMargins(-.infinity)
        default: preconditionFailure("unknown case")
        }
    }
}
