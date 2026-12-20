// SPDX-License-Identifier: Apache-2.0
import Foundation

@main
struct ScenarioSnapshotSelectionTests {
    static func decode<T: Decodable>(_ type: T.Type, _ value: Any) throws -> T {
        let decoder = JSONDecoder()
        decoder.nonConformingFloatDecodingStrategy = .convertFromString(
            positiveInfinity: "+Infinity", negativeInfinity: "-Infinity", nan: "NaN")
        return try decoder.decode(type, from: JSONSerialization.data(withJSONObject: value))
    }

    static func node(_ name: String, _ frame: [Any], hidden: Bool = false,
                     children: [[String: Any]] = [], text: String = "") -> [String: Any] {
        ["class": name, "rootFrame": frame, "isHidden": hidden, "alpha": 1,
         "children": children, "text": ["string": text]]
    }

    static func main() throws {
        try testCountriesSearchPlacement()
        let hidden = node("UIView", [0, 0, 200, 400], hidden: true,
                          children: [node("<private>", [10, 20, 180, 40])])
        let invalid = node("<private>", [10, "NaN", 180, 40])
        let first = node("<private>", [10, 100, 180, 40], text: "first")
        let second = node("<private>", [10, 160, 180, 40], text: "second")
        let window = node("UIWindow", [0, 0, 200, 400], children: [hidden, invalid, second, first])
        let snapshot = try decode(SnapshotNode.self, window)
        let selectors = try decode([SnapshotSelector].self, [
            ["classes": ["UIButton"], "width": [150, 190], "height": [35, 45], "region": [0, 0, 1, 1]],
            ["width": [150, 190], "height": [35, 45], "region": [0, 0, 1, 1], "point": [0.25, 0.5]]
        ])
        precondition(snapshot.coordinate(matching: selectors) == CGPoint(x: 0.275, y: 0.3))
        let front = try decode([SnapshotSelector].self, [
            ["width": [150, 190], "height": [35, 45], "region": [0, 0, 1, 1], "order": "front"]
        ])
        let reorderedWindow = node("UIWindow", [0, 0, 200, 400], children: [first, second, hidden, invalid])
        let reordered = try decode(SnapshotNode.self, reorderedWindow)
        precondition(reordered.coordinate(matching: front) == CGPoint(x: 0.5, y: 0.45))
        let hiddenOnly = try decode(SnapshotNode.self, node("UIWindow", [0, 0, 200, 400], children: [hidden, invalid]))
        precondition(hiddenOnly.coordinate(matching: selectors) == nil)
        let hits = snapshot.views(at: CGPoint(x: 20, y: 120))
        precondition(hits == [
            "UIWindow rootFrame=[0.0, 0.0, 200.0, 400.0] hidden=false alpha=1.0",
            "  UIView rootFrame=[0.0, 0.0, 200.0, 400.0] hidden=true alpha=1.0",
            "  <private> rootFrame=[10.0, 100.0, 180.0, 40.0] hidden=false alpha=1.0"
        ])

        let relabeled = node("<private>", [10, 100, 180, 40], text: "different")
        let changedLabel = try decode(SnapshotNode.self, node("UIWindow", [0, 0, 200, 400],
                                                              children: [hidden, invalid, second, relabeled]))
        precondition(snapshot.structure == changedLabel.structure)
        precondition(snapshot.structure != reordered.structure)

        var stability = SnapshotStability()
        for _ in 0..<5 {
            precondition(!stability.observe(snapshot, ready: false, changedFrom: nil))
            precondition(!stability.observe(snapshot, ready: true, changedFrom: snapshot.structure))
        }
        for _ in 0..<3 {
            precondition(!stability.observe(snapshot, ready: true, changedFrom: reordered.structure))
        }
        precondition(stability.observe(changedLabel, ready: true, changedFrom: reordered.structure))
        precondition(!stability.observe(reordered, ready: true, changedFrom: nil))
        precondition(!stability.observe(snapshot, ready: true, changedFrom: nil))

        let nonfiniteRoot = try decode(SnapshotNode.self, node("UIWindow", [0, 0, "+Infinity", 400]))
        precondition(nonfiniteRoot.coordinate(matching: selectors) == nil)
        for _ in 0..<5 { precondition(!stability.observe(nonfiniteRoot, ready: true, changedFrom: nil)) }
        do {
            _ = try decode(SnapshotNode.self, node("UIWindow", [0, 0, 200]))
            preconditionFailure("malformed frame decoded")
        } catch { }
    }

    static func testCountriesSearchPlacement() throws {
        struct Step: Decodable {
            let id: String
            let coordinate: [SnapshotSelector]?
        }
        struct Manifest: Decodable { let steps: [Step] }
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let manifest = try JSONDecoder().decode(Manifest.self, from: data)
        guard let selectors = manifest.steps.first(where: { $0.id == "search" })?.coordinate else {
            preconditionFailure("missing Countries search coordinate selectors")
        }
        let topFrame = [20, 100, 360, 40]
        let bottomFrame = [20, 700, 360, 48]
        let topDecoy = node("<private>", topFrame)
        let bottomDecoy = node("<private>", bottomFrame)
        let topField = node("UITextField", topFrame)
        let bottomField = node("UISearchBar", bottomFrame)
        let topPoint = CGPoint(x: 0.5, y: 0.15)
        let bottomPoint = CGPoint(x: 0.5, y: 0.905)

        func coordinate(_ children: [[String: Any]]) throws -> CGPoint? {
            let window = node("UIWindow", [0, 0, 400, 800], children: children)
            return try decode(SnapshotNode.self, window).coordinate(matching: selectors)
        }
        let bottomClassMatch = try coordinate([topDecoy, bottomField])
        let topClassMatch = try coordinate([topField, bottomDecoy])
        let geometryMatch = try coordinate([topDecoy, bottomDecoy])
        let topGeometryMatch = try coordinate([topDecoy])
        precondition(bottomClassMatch == bottomPoint)
        precondition(topClassMatch == topPoint)
        precondition(geometryMatch == bottomPoint)
        precondition(topGeometryMatch == topPoint)
        let recordedField = node("<private>", [33, 803, 336, 38])
        let overlay = node("<private>", [376, 798, 10, 31])
        let recordedWindow = node("UIWindow", [0, 0, 402, 874], children: [recordedField, overlay])
        let recorded = try decode(SnapshotNode.self, recordedWindow)
        precondition(recorded.coordinate(matching: selectors) == CGPoint(x: 117.0 / 402, y: 822.0 / 874))
    }
}
