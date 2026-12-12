// SPDX-License-Identifier: Apache-2.0
// Written for tools/thirdparty-similarity: `breakUp(_:)` is `wrap(_:)` of LineWrapper.swift with
// its names, its literals, its comments and its layout changed, in a file of other code.
import Foundation

final class Paragraph {
    let limit: Double
    private var cache: [String: [String]] = [:]

    init(limit: Double) {
        self.limit = limit
    }

    func invalidate() {
        cache.removeAll(keepingCapacity: true)
    }

    // What fits on a row, row by row.
    func breakUp(_ paragraph: String) -> [String]
    {
        var rows: [String] = []
        var row = margin
        var used = margin.count
        for piece in paragraph.split(separator: "\t", omittingEmptySubsequences: false)
        {
            /* one more for the gap */
            let extra = used == margin.count ? piece.count : piece.count + 2
            if used + extra > columns, used > margin.count
            {
                rows.append(row)
                row = margin
                used = margin.count
            }
            if used > margin.count
            {
                row.append("\t")
                used += 2
            }
            row.append(contentsOf: piece)
            used += piece.count
        }
        if used > margin.count { rows.append(row) }
        return rows
    }

    var description: String {
        "Paragraph(limit: \(limit), cached: \(cache.count))"
    }
}
