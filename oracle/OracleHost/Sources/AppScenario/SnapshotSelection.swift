// SPDX-License-Identifier: Apache-2.0
import Foundation

// The scenario selectors consume the geometry in ProbeKit's snapshot schema 1.
struct SnapshotSelector: Decodable {
    let width: [Double]
    let height: [Double]
    let region: [Double]
    let classes: [String]?
    let point: [Double]?
    let order: String?
}

struct SnapshotWait: Decodable {
    let fixtures: [Int]
    let changed: Bool
    let match: [SnapshotSelector]?
}

// The fixture protocol marks what it served with `served-<index>`. Before a relaunch the marks are set
// aside, so that a wait counts what the new process was served; app_scenario.py still counts them all.
func setAsideServedFixtures(in directory: URL) throws {
    let files = FileManager.default
    for name in try files.contentsOfDirectory(atPath: directory.path) where name.hasPrefix("served-") {
        let aside = directory.appendingPathComponent("earlier-" + name)
        if files.fileExists(atPath: aside.path) { try files.removeItem(at: aside) }
        try files.moveItem(at: directory.appendingPathComponent(name), to: aside)
    }
}

struct SnapshotDocument: Decodable {
    struct Record: Decodable {
        let kind: String
        let key: String
        let value: SnapshotNode
    }
    let schema: Int
    let probe: String
    let records: [Record]

    func tree() throws -> SnapshotNode {
        guard schema == 1, probe == "App/Scenario/Step", records.count == 1,
              records[0].kind == "snapshot", records[0].key == "tree" else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return records[0].value
    }
}

struct SnapshotNode: Decodable {
    let className: String
    let rootFrame: [Double]
    let isHidden: Bool
    let alpha: Double
    let children: [SnapshotNode]

    enum CodingKeys: String, CodingKey {
        case className = "class"
        case rootFrame, isHidden, alpha, children
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        className = try container.decode(String.self, forKey: .className)
        rootFrame = try container.decode([Double].self, forKey: .rootFrame)
        isHidden = try container.decode(Bool.self, forKey: .isHidden)
        alpha = try container.decode(Double.self, forKey: .alpha)
        children = try container.decode([SnapshotNode].self, forKey: .children)
        guard !className.isEmpty, rootFrame.count == 4 else {
            throw CocoaError(.fileReadCorruptFile)
        }
    }

    var rect: CGRect {
        guard rootFrame.count == 4, rootFrame.allSatisfy(\.isFinite),
              rootFrame[2] > 0, rootFrame[3] > 0 else { return .null }
        let frame = CGRect(x: rootFrame[0], y: rootFrame[1], width: rootFrame[2], height: rootFrame[3])
        return frame.maxX.isFinite && frame.maxY.isFinite ? frame : .null
    }

    // Only geometry, visibility and tree structure participate in stability.
    // Round geometry to points to ignore fractional presentation jitter.
    struct Structure: Equatable {
        let className: String
        let frame: [String]
        let hidden: Bool
        let alpha: String
        let children: [Structure]
    }

    var structure: Structure {
        Structure(className: className, frame: rootFrame.map { String($0.rounded()) },
                  hidden: isHidden, alpha: String((alpha * 100).rounded()), children: children.map(\.structure))
    }

    private func visibleNodes() -> [SnapshotNode] {
        guard !isHidden, alpha.isFinite, alpha > 0 else { return [] }
        return [self] + children.flatMap { $0.visibleNodes() }
    }

    // Include overlapping and hidden views: this is a geometric inventory,
    // independent of which view actually receives the event.
    func views(at point: CGPoint, depth: Int = 0) -> [String] {
        let line = String(repeating: "  ", count: depth) +
            "\(className) rootFrame=\(rootFrame) hidden=\(isHidden) alpha=\(alpha)"
        return (rect.contains(point) ? [line] : []) + children.flatMap {
            $0.views(at: point, depth: depth + 1)
        }
    }

    // Returns a normalized window coordinate. A selector describes a visible
    // view's size and where its center lies; alternatives are tried in order.
    func coordinate(matching selectors: [SnapshotSelector]) -> CGPoint? {
        let window = rect
        guard !window.isNull else { return nil }
        let nodes = visibleNodes()
        for selector in selectors {
            var candidates: [CGRect] = []
            for node in nodes {
                let frame = node.rect
                guard !frame.isNull, selector.classes?.contains(node.className) != false,
                      selector.width[0] <= frame.width, frame.width <= selector.width[1],
                      selector.height[0] <= frame.height, frame.height <= selector.height[1] else { continue }
                let x = (frame.midX - window.minX) / window.width
                let y = (frame.midY - window.minY) / window.height
                guard selector.region[0] <= x, x <= selector.region[2],
                      selector.region[1] <= y, y <= selector.region[3] else { continue }
                candidates.append(frame)
            }
            if selector.order == "front" {
                candidates.reverse()
            } else {
                candidates.sort {
                    if $0.midY != $1.midY { return $0.midY < $1.midY }
                    if $0.midX != $1.midX { return $0.midX < $1.midX }
                    return $0.width * $0.height > $1.width * $1.height
                }
            }
            for frame in candidates {
                let point = selector.point ?? [0.5, 0.5]
                let target = CGPoint(x: frame.minX + frame.width * point[0],
                                     y: frame.minY + frame.height * point[1])
                if window.contains(target) {
                    return CGPoint(x: (target.x - window.minX) / window.width,
                                   y: (target.y - window.minY) / window.height)
                }
            }
        }
        return nil
    }
}

// A structural wait needs four consecutive matching captures, separated by
// the caller's sampling interval, after the required fixtures have been served.
struct SnapshotStability {
    private var candidate: SnapshotNode.Structure?
    private var consecutive = 0

    mutating func observe(_ tree: SnapshotNode, ready: Bool, changedFrom: SnapshotNode.Structure?) -> Bool {
        let structure = tree.structure
        guard ready, !tree.rect.isNull, structure != changedFrom else {
            candidate = nil
            consecutive = 0
            return false
        }
        if candidate == structure {
            consecutive += 1
        } else {
            candidate = structure
            consecutive = 1
        }
        return consecutive >= 4
    }
}
