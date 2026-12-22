// SPDX-License-Identifier: Apache-2.0
import CNashiClipper
import Testing

private struct Vertex: Hashable {
    var x, y, tag: Int64
    init(_ x: Int64, _ y: Int64, _ tag: Int64 = 0) { (self.x, self.y, self.tag) = (x, y, tag) }
}

private struct Answer {
    var status: NashiClipStatus
    var closed: [[Vertex]]
    var open: [[Vertex]]
}

/// The tag of every vertex the operation makes.
private let made: Int64 = 100

private func square(_ x: Int64, _ y: Int64, _ side: Int64, tag: Int64) -> [Vertex] {
    [Vertex(x, y, tag), Vertex(x + side, y, tag + 1), Vertex(x + side, y + side, tag + 2), Vertex(x, y + side, tag + 3)]
}

private func withPaths<T>(_ paths: [[Vertex]], _ body: (NashiClipPaths) -> T) -> T {
    let points = paths.joined().map { NashiClipPoint(x: $0.x, y: $0.y, tag: $0.tag) }
    let lengths = paths.map(\.count)
    return points.withUnsafeBufferPointer { points in
        lengths.withUnsafeBufferPointer { lengths in
            body(NashiClipPaths(points: points.baseAddress, lengths: lengths.baseAddress, count: paths.count))
        }
    }
}

private func read(_ paths: NashiClipPaths) -> [[Vertex]] {
    var next = 0
    return (0..<paths.count).map { path in
        (0..<paths.lengths![path]).map { _ in
            let point = paths.points![next]
            next += 1
            return Vertex(point.x, point.y, point.tag)
        }
    }
}

private func clip(_ operation: NashiClipOperation, _ rule: NashiClipFillRule, _ subjects: [[Vertex]],
                  open lines: [[Vertex]] = [], _ clips: [[Vertex]] = [], preserveCollinear: Bool = false) -> Answer {
    withPaths(subjects) { subjects in
        withPaths(lines) { lines in
            withPaths(clips) { clips in
                var closed = NashiClipPaths(), open = NashiClipPaths()
                let status = nashi_clip(operation, rule, preserveCollinear, subjects, lines, clips,
                                        { _, _, _, _, _, _ in made }, nil, &closed, &open)
                let answer = Answer(status: status, closed: read(closed), open: read(open))
                nashi_clip_free(&closed)
                nashi_clip_free(&open)
                return answer
            }
        }
    }
}

/// The vertices of each polygon without the order, which the operations do not promise.
private func sets(_ paths: [[Vertex]]) -> Set<Set<Vertex>> { Set(paths.map(Set.init)) }

private func area(_ paths: [[Vertex]]) -> Int64 {
    paths.reduce(0) { total, path in
        var twice: Int64 = 0
        for (index, p) in path.enumerated() {
            let q = path[(index + 1) % path.count]
            twice += p.x * q.y - q.x * p.y
        }
        return total + twice / 2
    }
}

private let first = square(0, 0, 10, tag: 1)
private let second = square(5, 5, 10, tag: 11)

@Test(arguments: [NashiClipEvenOdd, NashiClipNonZero])
func intersectionKeepsTheTagsOfTheCornersItTakes(rule: NashiClipFillRule) {
    let answer = clip(NashiClipIntersection, rule, [first], [second])
    #expect(answer.status == NashiClipDone)
    #expect(answer.closed.count == 1)
    #expect(sets(answer.closed) == [[Vertex(5, 5, 11), Vertex(10, 5, made), Vertex(10, 10, 3), Vertex(5, 10, made)]])
    #expect(answer.open.isEmpty)
}

@Test(arguments: [NashiClipEvenOdd, NashiClipNonZero])
func unionDifferenceAndSymmetricDifference(rule: NashiClipFillRule) {
    let union = clip(NashiClipUnion, rule, [first], [second])
    #expect(union.status == NashiClipDone && union.closed.count == 1)
    #expect(sets(union.closed) == [[Vertex(0, 0, 1), Vertex(10, 0, 2), Vertex(10, 5, made), Vertex(15, 5, 12),
                                    Vertex(15, 15, 13), Vertex(5, 15, 14), Vertex(5, 10, made), Vertex(0, 10, 4)]])
    let difference = clip(NashiClipDifference, rule, [first], [second])
    #expect(difference.status == NashiClipDone && difference.closed.count == 1)
    #expect(area(difference.closed) == 75)
    #expect(Set(difference.closed.joined().map { [$0.x, $0.y] }) == [[0, 0], [10, 0], [10, 5], [5, 5], [5, 10], [0, 10]])
    let exclusive = clip(NashiClipSymmetricDifference, rule, [first], [second])
    #expect(exclusive.status == NashiClipDone)
    #expect(area(exclusive.closed) == 150)
}

@Test func theFillRuleDecidesAContourWithinOneOfTheSameDirection() {
    let nested = [square(0, 0, 10, tag: 1), square(2, 2, 6, tag: 11)]
    #expect(area(clip(NashiClipUnion, NashiClipNonZero, nested).closed) == 100)
    #expect(area(clip(NashiClipUnion, NashiClipEvenOdd, nested).closed) == 64)
}

@Test(arguments: [NashiClipEvenOdd, NashiClipNonZero])
func openLinesAreCutByThePolygons(rule: NashiClipFillRule) {
    let line = [[Vertex(-5, 5, 21), Vertex(15, 5, 22)]]
    let inside = clip(NashiClipIntersection, rule, [], open: line, [first])
    #expect(inside.status == NashiClipDone && inside.closed.isEmpty && inside.open.count == 1)
    #expect(sets(inside.open) == [[Vertex(0, 5, made), Vertex(10, 5, made)]])
    let outside = clip(NashiClipDifference, rule, [], open: line, [first])
    #expect(outside.status == NashiClipDone && outside.closed.isEmpty && outside.open.count == 2)
    #expect(sets(outside.open) == [[Vertex(-5, 5, 21), Vertex(0, 5, made)], [Vertex(10, 5, made), Vertex(15, 5, 22)]])
}

@Test func aPointInsideAStraightSideStaysOnlyWhenAsked() {
    let side = [[Vertex(0, 0, 1), Vertex(5, 0, 2), Vertex(10, 0, 3), Vertex(10, 10, 4), Vertex(0, 10, 5)]]
    #expect(clip(NashiClipUnion, NashiClipNonZero, side, preserveCollinear: true).closed.map(\.count) == [5])
    #expect(clip(NashiClipUnion, NashiClipNonZero, side, preserveCollinear: false).closed.map(\.count) == [4])
}

@Test func coordinatesBeyondTheRangeAreRefused() {
    let limit = NashiClipMaximumCoordinate
    for coordinate in [limit + 1, -limit - 1, Int64.max, Int64.min] {
        for point in [Vertex(coordinate, 0), Vertex(0, coordinate)] {
            let answer = clip(NashiClipUnion, NashiClipNonZero, [[point, Vertex(1, 0), Vertex(0, 1)]])
            #expect(answer.status == NashiClipOutOfRange && answer.closed.isEmpty && answer.open.isEmpty)
        }
    }
    let widest = [[Vertex(-limit, -limit), Vertex(limit, -limit), Vertex(limit, limit), Vertex(-limit, limit)]]
    let answer = clip(NashiClipUnion, NashiClipNonZero, widest)
    #expect(answer.status == NashiClipDone && answer.closed.map(\.count) == [4])
}

@Test func missingArgumentsAreRefused() {
    var closed = NashiClipPaths(), open = NashiClipPaths()
    let none = NashiClipPaths(), unread = NashiClipPaths(points: nil, lengths: nil, count: 1)
    #expect(nashi_clip(NashiClipUnion, NashiClipNonZero, false, none, none, none, nil, nil, &closed, &open)
            == NashiClipInvalidArgument)
    #expect(nashi_clip(NashiClipUnion, NashiClipNonZero, false, unread, none, none,
                       { _, _, _, _, _, _ in 0 }, nil, &closed, &open) == NashiClipInvalidArgument)
}
