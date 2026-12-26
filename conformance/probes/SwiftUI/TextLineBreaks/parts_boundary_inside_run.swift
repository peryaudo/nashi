// SPDX-License-Identifier: Apache-2.0
// A text of two parts whose boundary lies inside a kana run or a Latin word.
// Lines are found by comparing the drawn text with texts whose breaks are explicit.
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private typealias Run = (Int, Int) -> Text

private struct Case {
    let key: String
    let characters: [Character]
    let run: Run
    var font: Font
    var locale = "en_US"
    var width: CGFloat = 0
    var limit: Int? = nil
    var mode: Text.TruncationMode = .tail
}

private struct Bitmap {
    let width: Int
    let height: Int
    var bytes: [UInt8]
}

@MainActor
private func styled<V: View>(_ view: V, _ item: Case) -> some View {
    view.font(item.font).environment(\.locale, Locale(identifier: item.locale))
}

@MainActor
private func size(_ text: Text, _ item: Case, offered: CGFloat? = nil) -> CGSize {
    let root = styled(text, item).lineLimit(offered == nil ? nil : item.limit).truncationMode(item.mode)
    let proposal = CGSize(width: offered ?? 10000, height: 10000)
    return UIHostingController(rootView: root).sizeThatFits(in: proposal)
}

// Draws views in cells of one size, one pixel a point, and returns the pixels of each cell.
@MainActor
private func draw(_ views: [AnyView], cellWidth: Int, cellHeight: Int, in window: UIWindow) -> [Bitmap] {
    var result: [Bitmap] = []
    let columns = max(1, 1600 / cellWidth)
    let rows = max(1, 1200 / cellHeight)
    var first = 0
    while first < views.count {
        let group = Array(views[first..<min(views.count, first + columns * rows)])
        let used = (group.count + columns - 1) / columns
        let width = columns * cellWidth
        let height = max(240, used * cellHeight)
        let root = ZStack(alignment: .topLeading) {
            ForEach(0..<group.count, id: \.self) { index in
                group[index]
                    .frame(width: CGFloat(cellWidth), height: CGFloat(cellHeight), alignment: .topLeading)
                    .offset(x: CGFloat((index % columns) * cellWidth), y: CGFloat((index / columns) * cellHeight))
            }
        }
        .frame(width: CGFloat(width), height: CGFloat(height), alignment: .topLeading)
        .environment(\.colorScheme, .light)
        .frame(width: CGFloat(width), height: CGFloat(height), alignment: .topLeading)
        .ignoresSafeArea()
        let host = UIHostingController(rootView: root)
        window.frame = CGRect(x: 0, y: 0, width: width, height: height)
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.01)
        window.layoutIfNeeded()
        host.view.backgroundColor = .clear
        let info = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info)!
        context.clear(CGRect(x: 0, y: 0, width: width, height: height))
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        host.view.layer.render(in: context)
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        let stride = context.bytesPerRow
        for index in group.indices {
            let x = (index % columns) * cellWidth
            let y = (index / columns) * cellHeight
            var bytes: [UInt8] = []
            bytes.reserveCapacity(cellWidth * cellHeight * 4)
            for row in y..<(y + cellHeight) {
                let begin = data + row * stride + x * 4
                bytes.append(contentsOf: UnsafeBufferPointer(start: begin, count: cellWidth * 4))
            }
            result.append(Bitmap(width: cellWidth, height: cellHeight, bytes: bytes))
        }
        withExtendedLifetime(context) {}
        first += group.count
    }
    return result
}

// The difference of two pictures over some rows and columns, in the means of 4 by 4 blocks of red and
// alpha, so that a shift by a part of a pixel counts for little. Nil when a block differs by a glyph.
private func difference(_ a: Bitmap, _ b: Bitmap, top: Int, bottom: Int, columns: Int) -> Int? {
    let end = min(bottom, min(a.height, b.height))
    let limit = max(0, min(columns, a.width))
    if end <= top || limit == 0 { return nil }
    var total = 0
    return a.bytes.withUnsafeBufferPointer { left -> Int? in
        b.bytes.withUnsafeBufferPointer { right -> Int? in
            var y = top
            while y < end {
                var x = 0
                while x < limit {
                    var red = 0
                    var alpha = 0
                    var row = y
                    while row < min(y + 4, end) {
                        var index = (row * a.width + x) * 4
                        let last = (row * a.width + min(x + 4, limit)) * 4
                        while index < last {
                            red &+= Int(left[index]) &- Int(right[index])
                            alpha &+= Int(left[index &+ 3]) &- Int(right[index &+ 3])
                            index &+= 4
                        }
                        row &+= 1
                    }
                    let worst = max(abs(red), abs(alpha))
                    if worst > 56 * 16 { return nil }
                    total &+= abs(red) &+ abs(alpha)
                    x &+= 4
                }
                y &+= 4
            }
            return total
        }
    }
}

// The last column with ink over some rows, so that a thin mark more or less at a line's end counts.
private func extent(_ a: Bitmap, top: Int, bottom: Int) -> Int {
    var last = -1
    a.bytes.withUnsafeBufferPointer { bytes in
        for y in top..<max(top, min(bottom, a.height)) {
            var x = a.width - 1
            while x > last {
                if bytes[(y * a.width + x) * 4 + 3] > 40 { last = x; break }
                x -= 1
            }
        }
    }
    return last
}

private struct Candidate {
    let string: String
    let text: Text
    let next: Int
    var width: CGFloat = 0
    var height: CGFloat = 0
}

private let ellipsis = "\u{2026}"

private func candidates(_ item: Case, line: Int, from start: Int) -> [Candidate] {
    let count = item.characters.count
    func part(_ a: Int, _ b: Int) -> String { String(item.characters[a..<b]) }
    var result: [Candidate] = []
    let most = min(count, start + 22)
    if let limit = item.limit, line == limit - 1 {
        let mark = Text(verbatim: ellipsis)
        switch item.mode {
        case .tail:
            for end in (start + 1)...most {
                result.append(Candidate(string: part(start, end) + ellipsis, text: item.run(start, end) + mark, next: count))
            }
        case .head:
            for begin in max(start, count - 22)..<count {
                result.append(Candidate(string: ellipsis + part(begin, count), text: mark + item.run(begin, count), next: count))
            }
        default:
            for front in 1...9 where start + front <= count {
                for back in max(1, front - 2)...(front + 2) where count - back >= start + front {
                    result.append(Candidate(string: part(start, start + front) + ellipsis + part(count - back, count),
                                            text: item.run(start, start + front) + mark + item.run(count - back, count), next: count))
                }
            }
        }
        return result
    }
    for end in (start + 1)...most where item.characters[end - 1] != " " {
        result.append(Candidate(string: part(start, end), text: item.run(start, end), next: end))
    }
    return result
}

// Records, for each case, the size of the text at its width and the characters on each drawn line.
// A line marked with "~" matches an explicit line except near its right end; "?" matches none.
@MainActor
private func observe(_ r: Recorder, _ cases: [Case]) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    let cellWidth = Int((cases.map { $0.width }.max() ?? 0).rounded(.up)) + 48
    let sizes = cases.map { size($0.run(0, $0.characters.count), $0, offered: $0.width) }
    let cellHeight = Int((sizes.map { $0.height }.max() ?? 0).rounded(.up)) + 16
    let subjects = draw(cases.map { item in
        AnyView(styled(item.run(0, item.characters.count), item).lineLimit(item.limit).truncationMode(item.mode)
            .frame(width: item.width, alignment: .leading))
    }, cellWidth: cellWidth, cellHeight: cellHeight, in: window)
    var found = cases.map { _ in [String]() }
    var before = cases.map { _ in [Text]() }
    var starts = cases.map { _ in 0 }
    for line in 0..<6 {
        var tops = cases.map { _ in CGFloat(0) }
        var waiting: [Int: [Candidate]] = [:]
        var leads = cases.map { _ in Text(verbatim: "") }
        for (index, item) in cases.enumerated() {
            var start = starts[index]
            while start < item.characters.count && item.characters[start] == " " { start += 1 }
            if start >= item.characters.count { continue }
            if let first = before[index].first {
                var joined = first
                for earlier in before[index].dropFirst() { joined = joined + Text(verbatim: "\n") + earlier }
                tops[index] = size(joined, item).height
                leads[index] = joined + Text(verbatim: "\n")
            }
            if tops[index] > sizes[index].height - 4 { starts[index] = item.characters.count; continue }
            var list: [Candidate] = []
            for var candidate in candidates(item, line: line, from: start) {
                let natural = size(candidate.text, item)
                if natural.width > item.width + 24 { continue }
                candidate.width = natural.width
                candidate.height = natural.height
                list.append(candidate)
            }
            let truncated = item.limit.map { line == $0 - 1 } ?? false
            if truncated {
                waiting[index] = list.filter { $0.width >= item.width - 3 * 14 }
            } else {
                // The longest that fits, the shortest that does not, then the shorter ones.
                let fitting = Array(list.filter { $0.width <= item.width + 1 }.reversed())
                let over = list.filter { $0.width > item.width + 1 }
                waiting[index] = Array(fitting.prefix(1)) + Array(over.prefix(1)) + Array(fitting.dropFirst()) + Array(over.dropFirst())
            }
        }
        if waiting.isEmpty { break }
        var taken: [Int: Candidate] = [:]
        var marked: [Int: Candidate] = [:]
        var offset = 0
        // The longest candidates first; the rest only where none of them matches.
        for batch in [2, 4, 1000] {
            var owners: [(Int, Candidate)] = []
            var views: [AnyView] = []
            for index in waiting.keys.sorted() where taken[index] == nil {
                let list = waiting[index]!
                let item = cases[index]
                let truncated = item.limit.map { line == $0 - 1 } ?? false
                let from = truncated ? (offset == 0 ? 0 : list.count) : offset
                let to = truncated ? list.count : min(list.count, offset + batch)
                for candidate in list.dropFirst(from).prefix(max(0, to - from)) {
                    owners.append((index, candidate))
                    views.append(AnyView(styled(leads[index] + candidate.text, item).fixedSize()))
                }
            }
            offset += batch
            if views.isEmpty { continue }
            // Cells only as tall as the lines down to this one.
            let needed = owners.map { Int((tops[$0.0] + $0.1.height).rounded(.up)) + 4 }.max() ?? cellHeight
            let drawn = draw(views, cellWidth: cellWidth, cellHeight: needed, in: window)
            var scores: [Int: Int] = [:]
            var partial: Set<Int> = []
            for (position, (index, candidate)) in owners.enumerated() {
                let truncated = cases[index].limit.map { line == $0 - 1 } ?? false
                if taken[index] != nil && !truncated { continue }
                let top = Int(tops[index].rounded(.up)) + (line == 0 ? 0 : 1)
                let bottom = Int((tops[index] + candidate.height).rounded(.down)) - 1
                if let score = difference(subjects[index], drawn[position], top: top, bottom: bottom, columns: cellWidth),
                   abs(extent(subjects[index], top: top, bottom: bottom) - extent(drawn[position], top: top, bottom: bottom)) <= 2 {
                    if score < scores[index] ?? Int.max {
                        scores[index] = score
                        taken[index] = candidate
                    }
                } else if marked[index] == nil && !partial.contains(index) && candidate.width > 14
                            && difference(subjects[index], drawn[position], top: top, bottom: bottom,
                                          columns: Int(candidate.width - 14)) != nil {
                    marked[index] = candidate
                    partial.insert(index)
                }
            }
        }
        for index in waiting.keys.sorted() {
            if let best = taken[index] {
                found[index].append(best.string)
                before[index].append(best.text)
                starts[index] = best.next
            } else if let near = marked[index] {
                found[index].append("~" + near.string)
                before[index].append(near.text)
                starts[index] = near.next
            } else {
                found[index].append("?")
                starts[index] = cases[index].characters.count
            }
        }
    }
    for (index, item) in cases.enumerated() {
        r.record(item.key + ".offered", Double(item.width), as: .geometry)
        r.record(item.key + ".size", sizes[index], as: .geometry)
        r.record(item.key + ".lines", found[index])
    }
}

private func plain(_ string: String) -> Run {
    let characters = Array(string)
    return { a, b in Text(verbatim: String(characters[a..<b])) }
}

private func made(_ key: String, _ string: String, _ font: Font, locale: String = "en_US") -> Case {
    Case(key: key, characters: Array(string), run: plain(string), font: font, locale: locale)
}

// The case at a width a little below and a little above the natural width of the first characters.
@MainActor
private func around(_ item: Case, _ count: Int, below: Bool = true) -> [Case] {
    let natural = size(item.run(0, count), item).width
    return (below ? [(".below", CGFloat(-1)), (".above", CGFloat(1))] : [(".above", CGFloat(1))]).map { name, step in
        var copy = item
        copy.width = natural + step
        return Case(key: copy.key + name, characters: copy.characters, run: copy.run, font: copy.font,
                    locale: copy.locale, width: copy.width, limit: copy.limit, mode: copy.mode)
    }
}

private let face = "BIZUDGothic-Regular"

@MainActor
private func withFace(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: face, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + face + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: face, size: 20)?.fontName == face else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    body()
}

@MainActor
func probe_SwiftUI_TextLineBreaks_parts_boundary_inside_run(_ r: Recorder) {
    withFace(r) {
        let font = Font.custom(face, fixedSize: 20)
        let other = Font.custom(face, fixedSize: 24)
        // The run over a string whose characters from the boundary on are another part.
        func split(_ string: String, _ boundary: Int, _ join: @escaping (String, String) -> Text) -> Run {
            let characters = Array(string)
            return { a, b in
                let middle = min(max(boundary, a), b)
                return join(String(characters[a..<middle]), String(characters[middle..<b]))
            }
        }
        let joins: [(String, (String, String) -> Text)] = [
            ("sumColor", { Text(verbatim: $0) + Text(verbatim: $1).foregroundColor(.red) }),
            ("sumSize", { Text(verbatim: $0) + Text(verbatim: $1).font(other) }),
            ("attributedColor", { first, second in
                var tail = AttributedString(second)
                tail.foregroundColor = Color.red
                return Text(AttributedString(first) + tail)
            }),
            ("attributedSize", { first, second in
                var tail = AttributedString(second)
                tail.font = other
                return Text(AttributedString(first) + tail)
            })
        ]
        let texts: [(String, String, Int, Int)] = [
            ("insideKana", "今はさんぽをする", 4, 5),
            ("insideWord", "答はabcdefです", 5, 5)
        ]
        var cases: [Case] = []
        for (key, string, boundary, count) in texts {
            cases += around(made(key + ".one", string, font), count)
            for (name, join) in joins {
                cases += around(Case(key: key + "." + name, characters: Array(string), run: split(string, boundary, join), font: font),
                                count)
            }
        }
        observe(r, cases)
    }
}
