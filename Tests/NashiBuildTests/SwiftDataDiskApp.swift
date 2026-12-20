// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData

@Model final class DiskParent {
    var name: String
    var children: [DiskChild] = []
    var signedZero: Double = -0.0
    var notANumber: Double = .nan
    var infinity: Float = -.infinity
    init(_ name: String) { self.name = name }
}

@Model final class DiskChild {
    var name: String
    var target: DiskTarget
    init(_ name: String, target: DiskTarget) {
        self.name = name
        self.target = target
    }
}

@Model final class DiskTarget {
    var value: Int
    init(_ value: Int) { self.value = value }
}

@Model final class DifferentRow {
    var value: Int = 0
    init() {}
}

@main struct DiskApp {
    static func main() throws {
        let mode = CommandLine.arguments[1]
        let schema = mode == "different" ? Schema([DifferentRow.self]) : Schema([DiskParent.self, DiskChild.self, DiskTarget.self])
        let configuration = ModelConfiguration(nil, schema: schema, isStoredInMemoryOnly: false)
        let container = try ModelContainer(for: schema, configurations: mode == "implicit" ? [] : [configuration])
        let context = ModelContext(container)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        switch mode {
        case "write":
            let parent = DiskParent("parent")
            parent.children = [DiskChild("child", target: DiskTarget(7))]
            context.insert(parent)
            try context.save()
            print(try encoder.encode(parent.persistentModelID).base64EncodedString())
        case "read":
            let rows = try context.fetch(FetchDescriptor<DiskParent>())
            precondition(rows.count == 1 && rows[0].name == "parent")
            precondition(rows[0].children.map(\.name) == ["child"])
            let targets = try context.fetch(FetchDescriptor<DiskTarget>())
            precondition(targets.count == 1 && targets[0].value == 7)
            precondition(rows[0].children[0].target === targets[0])
            precondition(rows[0].signedZero == 0 && rows[0].signedZero.sign == .minus)
            precondition(rows[0].notANumber.isNaN && rows[0].infinity == -.infinity)
            print(try encoder.encode(rows[0].persistentModelID).base64EncodedString())
        case "empty", "implicit":
            let rows = try context.fetch(FetchDescriptor<DiskParent>())
            precondition(rows.isEmpty)
        case "saveFailure":
            context.insert(DiskParent("pending"))
            do {
                try context.save()
                fatalError("Save unexpectedly succeeded")
            } catch {
                precondition(context.hasChanges)
            }
        case "different":
            break
        default:
            fatalError("Unknown mode")
        }
    }
}
