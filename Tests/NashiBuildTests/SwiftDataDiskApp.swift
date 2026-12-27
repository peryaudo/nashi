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

@Model final class CrashRow {
    var value: Int
    var payload: Data
    init(_ value: Int) {
        self.value = value
        payload = Data(repeating: UInt8(value), count: 8_192)
    }
}

private enum AddedDefault {
    @Model final class DiskParent {
        var name: String
        var children: [DiskChild] = []
        var signedZero: Double = -0.0
        var notANumber: Double = .nan
        var infinity: Float = -.infinity
        var added: Int = 42
        init(_ name: String) { self.name = name }
    }
}

private enum AddedRequired {
    @Model final class DiskParent {
        var name: String
        var children: [DiskChild] = []
        var signedZero: Double = -0.0
        var notANumber: Double = .nan
        var infinity: Float = -.infinity
        var added: Int
        init(_ name: String, added: Int) { self.name = name; self.added = added }
    }
}

private enum ChangedType {
    @Model final class DiskParent {
        var name: Int
        var children: [DiskChild] = []
        var signedZero: Double = -0.0
        var notANumber: Double = .nan
        var infinity: Float = -.infinity
        init(_ name: Int) { self.name = name }
    }
}

@main struct DiskApp {
    static func main() throws {
        let mode = CommandLine.arguments[1]
        let schema: Schema
        switch mode {
        case "different": schema = Schema([DifferentRow.self])
        case "addedDefault": schema = Schema([AddedDefault.DiskParent.self])
        case "addedRequired": schema = Schema([AddedRequired.DiskParent.self])
        case "changedType": schema = Schema([ChangedType.DiskParent.self])
        case "seed", "updateOne", "reload", "seedReload":
            schema = Schema([DiskTarget.self])
        case "seedCrash", "crashSave", "inspectCrash": schema = Schema([CrashRow.self])
        default: schema = Schema([DiskParent.self, DiskChild.self, DiskTarget.self])
        }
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
            precondition(rows[0].signedZero == 0 && rows[0].signedZero.sign == .plus)
            precondition(rows[0].notANumber == 0 && rows[0].infinity == -.infinity)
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
            let count = try context.fetchCount(FetchDescriptor<DifferentRow>())
            precondition(count == 0)
        case "addedRequired", "changedType":
            // The Python test requires initialization to fail.
            return
        case "addedDefault":
            let rows = try context.fetch(FetchDescriptor<AddedDefault.DiskParent>())
            precondition(rows.map(\.added) == [42])
        case "seed", "seedReload":
            let count = mode == "seed" ? 5_000 : 18
            for value in 0..<count { context.insert(DiskTarget(value)) }
            try context.save()
        case "updateOne":
            let rows = try context.fetch(FetchDescriptor<DiskTarget>())
            precondition(rows.count == 5_000)
            rows[0].value = -1
            try context.save()
        case "reload":
            let peer = try ModelContext(ModelContainer(for: schema, configurations: [configuration]))
            let descriptor = FetchDescriptor<DiskTarget>()
            let before = try context.fetchCount(descriptor)
            let unchanged = try context.fetchCount(descriptor)
            precondition(before == 18 && unchanged == before)
            peer.insert(DiskTarget(99))
            try peer.save()
            let peerCount = try peer.fetchCount(descriptor)
            precondition(peerCount == 19)
            let after = try context.fetchCount(descriptor)
            let stable = try context.fetchCount(descriptor)
            precondition(after == 19 && stable == after)
        case "seedCrash":
            for value in 0..<18 { context.insert(CrashRow(value)) }
            try context.save()
        case "crashSave":
            let rows = try context.fetch(FetchDescriptor<CrashRow>())
            precondition(rows.count == 18)
            for row in rows {
                row.value += 100
                row.payload = Data(repeating: UInt8(row.value), count: 8_192)
            }
            try context.save()
        case "inspectCrash":
            let rows = try context.fetch(FetchDescriptor<CrashRow>())
            precondition(rows.allSatisfy { $0.payload == Data(repeating: UInt8($0.value), count: 8_192) })
            let values = rows.map(\.value).sorted()
            print(values.map(String.init).joined(separator: ","))
        default:
            fatalError("Unknown mode")
        }
    }
}
